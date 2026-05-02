-- B. Cada imagen no debe tener más de 5 procesamientos.
CREATE OR REPLACE FUNCTION fn_imagen_max_procesamientos()
    RETURNS TRIGGER AS
$$
DECLARE
    MAX_PROC_PER_IMG CONSTANT    integer := 5;
    cant_procesamientos_actuales integer;
BEGIN
    SELECT COUNT(*)
    INTO cant_procesamientos_actuales
    FROM p5p2e4_procesamiento p
    WHERE p.id_imagen = NEW.id_imagen
      AND p.id_paciente = NEW.id_paciente;

    IF (cant_procesamientos_actuales >= MAX_PROC_PER_IMG) THEN
        RAISE EXCEPTION 'La imagen alcanzo el limite: % de procesamientos', MAX_PROC_PER_IMG;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER tr_max_procesamientos_imagen
    BEFORE INSERT OR UPDATE OF id_paciente, id_imagen
    ON p5p2e4_procesamiento
    FOR EACH ROW
EXECUTE PROCEDURE fn_imagen_max_procesamientos();

-- C. Agregue dos atributos de tipo fecha a las tablas Imagen_medica y Procesamiento, una
-- indica la fecha de la imagen y la otra la fecha de procesamiento de la imagen y controle
-- que la segunda no sea menor que la primera.

ALTER TABLE p5p2e4_imagen_medica
    ADD COLUMN fecha_imagen DATE DEFAULT CURRENT_DATE NOT NULL;

ALTER TABLE p5p2e4_procesamiento
    ADD COLUMN fecha_procesamiento DATE DEFAULT CURRENT_DATE NOT NULL;

CREATE OR REPLACE FUNCTION fn_validar_fecha_procesamiento()
    RETURNS TRIGGER AS
$$
DECLARE
    is_fecha_valida boolean;
BEGIN
    -- Puedo usar exist por que en si imagen habra una sola con esa PK
    SELECT EXISTS(SELECT 1
                  FROM p5p2e4_imagen_medica i
                  WHERE i.id_imagen = NEW.id_imagen
                    AND i.id_paciente = NEW.id_paciente
                    AND i.fecha_imagen <= NEW.fecha_procesamiento)
    INTO is_fecha_valida;
    IF (NOT is_fecha_valida) THEN
        RAISE EXCEPTION 'La fecha de procesamiento debe ser mayor a la fecha de la imagen';
    END IF;

    RETURN NEW;
END;
$$
    LANGUAGE 'plpgsql';

CREATE TRIGGER tr_validar_fecha_proc
    -- importante validar la fk tambien ya que se si se cambia el padre debe dispararse la validacion nuevamente
    BEFORE INSERT OR UPDATE OF fecha_procesamiento, id_paciente, id_imagen
    ON p5p2e4_procesamiento
    FOR EACH ROW
EXECUTE PROCEDURE fn_validar_fecha_procesamiento();

CREATE OR REPLACE FUNCTION fn_validar_fecha_imagen()
    RETURNS TRIGGER AS
$$
DECLARE
    is_not_fecha_valida boolean;
BEGIN
    SELECT EXISTS(SELECT 1
                  FROM p5p2e4_procesamiento p
                  WHERE p.id_imagen = NEW.id_imagen
                    AND p.id_paciente = NEW.id_paciente
                    AND p.fecha_procesamiento < NEW.fecha_imagen)
    INTO is_not_fecha_valida;
    IF (is_not_fecha_valida) THEN
        RAISE EXCEPTION 'No puede haber una fecha de procesamiento menor a la fecha de la imagen';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER tr_validar_fecha_imagen
    BEFORE UPDATE OF fecha_imagen
    ON p5p2e4_imagen_medica
    FOR EACH ROW
EXECUTE PROCEDURE fn_validar_fecha_imagen();

-- D. Cada paciente sólo puede realizar dos FLUOROSCOPIA anuales.
CREATE OR REPLACE FUNCTION fn_evaluar_max_modalidad_anual()
    RETURNS TRIGGER AS
$$
DECLARE
    cant_imagenes integer;
BEGIN
    SELECT COUNT(*)
    INTO cant_imagenes
    FROM p5p2e4_imagen_medica
    WHERE modalidad = 'FLUOROSCOPIA'
      AND EXTRACT(YEAR FROM fecha_imagen) = EXTRACT(YEAR FROM NEW.fecha_imagen)
      AND id_paciente = NEW.id_paciente;

    IF (cant_imagenes >= 2) THEN
        RAISE EXCEPTION 'Se alcanzo el limite maximo de 2 fluroscopias anuales';
    END IF;

    RETURN NEW;
END;
$$
    LANGUAGE 'plpgsql';

CREATE TRIGGER tr_cant_max_fluroscopias
    BEFORE INSERT OR UPDATE OF modalidad
    ON p5p2e4_imagen_medica
    FOR EACH ROW
EXECUTE PROCEDURE fn_evaluar_max_modalidad_anual();

-- E. No se pueden aplicar algoritmos de costo computacional “O(n)” a imágenes de
-- FLUOROSCOPIA
CREATE OR REPLACE FUNCTION fn_validar_algoritmo_correcto()
    RETURNS TRIGGER AS
$$
DECLARE
    no_es_valido boolean;
BEGIN
    SELECT EXISTS(SELECT 1
                  FROM p5p2e4_imagen_medica i
                           JOIN p5p2e4_algoritmo a ON a.id_algoritmo = NEW.id_algoritmo
                  WHERE i.id_imagen = NEW.id_imagen
                    AND i.id_paciente = NEW.id_paciente
                    AND a.costo_computacional = 'O(n)'
                    AND i.modalidad = 'FLUOROSCOPIA')
    INTO no_es_valido;

    IF (no_es_valido) THEN
        RAISE EXCEPTION 'Las imagenes de FLUOROSCOPIA no pueden tener procesamientos con algoritmos O(n)';
    END IF;

    RETURN NEW;
END;
$$
    lANGUAGE 'plpgsql';

CREATE TRIGGER tr_validar_costo_computacional
    BEFORE INSERT OR UPDATE OF id_paciente, id_imagen, id_algoritmo
    ON p5p2e4_procesamiento
    FOR EACH ROW
EXECUTE PROCEDURE fn_validar_algoritmo_correcto();

CREATE OR REPLACE FUNCTION fn_validar_cambio_modalidad()
    RETURNS TRIGGER AS
$$
DECLARE
    existe_o_de_n boolean;
BEGIN
    IF (NEW.modalidad <> 'FLUOROSCOPIA') THEN
        RETURN NEW;
    END IF;

    SELECT EXISTS(SELECT 1
                  FROM p5p2e4_procesamiento p
                           JOIN p5p2e4_algoritmo a ON p.id_algoritmo = a.id_algoritmo
                  WHERE p.id_imagen = NEW.id_imagen
                    AND p.id_paciente = NEW.id_paciente
                    AND a.costo_computacional = 'O(n)')
    INTO existe_o_de_n;

    IF (existe_o_de_n AND NEW.modalidad = 'FLUOROSCOPIA') THEN
        RAISE EXCEPTION 'No puede haber ninguna FLUOROSCOPIA con costo computacional O(n)';
    END IF;

    RETURN NEW;
END;
$$
    LANGUAGE 'plpgsql';

CREATE TRIGGER tr_validar_cambio_modalidad
    BEFORE UPDATE OF modalidad
    ON p5p2e4_imagen_medica
    FOR EACH ROW
EXECUTE PROCEDURE fn_validar_cambio_modalidad();

CREATE OR REPLACE FUNCTION fn_validar_cambio_costo_computacional()
    RETURNS TRIGGER AS
$$
DECLARE
    existe_registro boolean;
BEGIN
    IF (NEW.costo_computacional <> 'O(n)') THEN
        RETURN NEW;
    END IF;
    SELECT EXISTS(SELECT 1
                  FROM p5p2e4_procesamiento p
                           JOIN p5p2e4_imagen_medica i ON p.id_imagen = i.id_imagen AND p.id_paciente = i.id_paciente
                  WHERE p.id_algoritmo = NEW.id_algoritmo
                    AND i.modalidad = 'FLUOROSCOPIA')
    INTO existe_registro;

    IF (existe_registro AND NEW.costo_computacional = 'O(n)') THEN
        RAISE EXCEPTION 'No puedo utilizar algoritmos de costo computacional O(n) en FLUOROSCOPIAS';
    END IF;

    RETURN NEW;
END;
$$
    LANGUAGE 'plpgsql';

CREATE TRIGGER tr_validar_cambio_costo_computacional
    BEFORE UPDATE OF costo_computacional
    ON p5p2e4_algoritmo
    FOR EACH ROW
EXECUTE PROCEDURE fn_validar_cambio_costo_computacional();