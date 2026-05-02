-- C. Cada palabra clave puede aparecer como máximo en 5 artículos.
CREATE OR REPLACE FUNCTION fn_maximo_articulos_palabra()
    RETURNS TRIGGER AS
$$
DECLARE
    cant_articulos integer;
BEGIN
    SELECT COUNT(*)
    into cant_articulos
    FROM p5p2e3_contiene c
    WHERE c.cod_palabra = NEW.cod_palabra
      AND c.idioma = NEW.idioma;

    IF (cant_articulos >= 5) THEN
        RAISE EXCEPTION 'La palabra clave ya está asignada al límite máximo de 5 artículos.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER tr_limite_palabras_por_articulo
    BEFORE insert OR update OF cod_palabra, idioma
    ON p5p2e3_contiene
    FOR EACH ROW
EXECUTE PROCEDURE fn_maximo_articulos_palabra();

-- D. Sólo los autores argentinos pueden publicar artículos que contengan más de 10 palabras
-- claves, pero con un tope de 15 palabras, el resto de los autores sólo pueden publicar
-- artículos que contengan hasta 10 palabras claves.

CREATE OR REPLACE FUNCTION fn_tope_articulos_artistas_argentinos()
    RETURNS TRIGGER AS
$$
DECLARE
    MAX_PALABRAS_AR_NAC_ARGENTINOS CONSTANT integer := 15;
    MAX_PALABRAS_AR_NAC_OTROS      CONSTANT integer := 10;
    cant_palabras                           integer;
    nacionalidad                            text;
BEGIN
    SELECT COUNT(c)
    INTO cant_palabras
    FROM p5p2e3_contiene c
    WHERE c.id_articulo = NEW.id_articulo;

    SELECT a.nacionalidad INTO nacionalidad FROM p5p2e3_articulo a WHERE a.id_articulo = NEW.id_articulo;

    IF (nacionalidad = 'Argentina' AND cant_palabras >= MAX_PALABRAS_AR_NAC_ARGENTINOS) THEN
        RAISE EXCEPTION 'Los articulos de nacionalidad Argentina tienen maximo de % palabras por articulo', MAX_PALABRAS_AR_NAC_ARGENTINOS;
    END IF;

    IF (nacionalidad <> 'Argentina' AND cant_palabras >= MAX_PALABRAS_AR_NAC_OTROS) THEN
        RAISE EXCEPTION 'Los articulos de otras nacionalidades tienen maximo % palabras por articulo', MAX_PALABRAS_AR_NAC_OTROS;
    END IF;

    RETURN NEW;
END;
$$
    LANGUAGE 'plpgsql';

CREATE TRIGGER tr_tope_articulos_artistas_argentinos
    BEFORE INSERT OR UPDATE OF id_articulo
    ON p5p2e3_contiene
    FOR EACH ROW
EXECUTE PROCEDURE fn_tope_articulos_artistas_argentinos();

