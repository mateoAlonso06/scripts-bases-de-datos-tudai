-- Ejercicio 1
-- a) A. No puede haber voluntarios de más de 70 años. Aquí como la edad es un dato que
-- depende de la fecha actual lo deberíamos controlar de otra manera.
-- A.Bis - Controlar que los voluntarios deben ser mayores a 18 años.
ALTER TABLE voluntario
    ADD CONSTRAINT CK_EDAD_VALIDA
        CHECK (
            EXTRACT(YEAR FROM AGE(CURRENT_DATE, fecha_nacimiento)) >= 18
            );

-- b) Ningún voluntario puede aportar más horas que las de su coordinador.
-- RI de tabla ya que solo necesitamos la tabla voluntario
ALTER TABLE voluntario
    ADD CONSTRAINT ck_horas_coordinador
        CHECK (NOT EXISTS (SELECT 1
                           FROM voluntario v
                                    JOIN voluntario c
                                         ON v.id_coordinador = c.nro_voluntario
                           WHERE v.horas_aportadas > c.horas_aportadas));

-- c). Las horas aportadas por los voluntarios deben estar dentro de los valores máximos y
-- mínimos consignados en la tarea.
-- RI global ya que involucra mas de una tabla
CREATE
ASSERTION ck_rango_horas_aportadas
    CHECK (NOT EXISTS(
       SELECT 1
       FROM voluntario v
       JOIN tarea t ON v.id_tarea = t.id_tarea
       WHERE v.horas_aportadas NOT BETWEEN t.min_horas AND t.max_horas
    ));

-- d). Todos los voluntarios deben realizar la misma tarea que su coordinador.
-- RI de tabla ya que solo necesitamos voluntario para obtener la informacion
ALTER TABLE voluntario
    ADD CONSTRAINT ck_misma_tarea
        CHECK (NOT EXISTS(SELECT 1
                          FROM voluntario v
                          WHERE v.id_tarea <> (SELECT c.id_tarea
                                               FROM voluntario c
                                               WHERE v.id_coordinador = c.nro_voluntario)));

-- pruebas para ver si funcionaria
SELECT v.*
FROM voluntario v
WHERE v.id_tarea != (SELECT c.id_tarea
                     FROM voluntario c
                     WHERE v.id_coordinador = c.nro_voluntario)
  AND v.e_mail = 'ossas@example.com';

INSERT INTO unc_esq_voluntario.voluntario (nro_voluntario, apellido, nombre, e_mail, fecha_nacimiento, id_tarea,
                                           horas_aportadas, id_institucion, id_coordinador)
VALUES (300, 'Perez', 'Juan', 'ossas@example.com', '2000-01-25', 'IT_PROG', 5000, 60, 123);

-- E. Los voluntarios no pueden cambiar de institución más de tres veces al año.
-- RI de tabla ya que solo involucra la intermedia que registra la inscripcion
ALTER TABLE historico
    ADD CONSTRAINT ck_limite_cambios_institucion
        CHECK (NOT EXISTS(SELECT 1
                          FROM historico h
                          GROUP BY h.nro_voluntario, EXTRACT(YEAR FROM h.fecha_inicio)
                          HAVING COUNT(DISTINCT id_institucion) > 3));

-- Saber cuantas veces se inscribio un voluntario al año
SELECT h.nro_voluntario, EXTRACT(YEAR FROM h.fecha_inicio), COUNT(nro_voluntario) AS cantidad_inscripciones
FROM historico h
GROUP BY h.nro_voluntario, EXTRACT(YEAR FROM h.fecha_inicio);

-- F. En el histórico, la fecha de inicio debe ser siempre menor que la fecha de finalización.
-- RI de tupla porque involucra mas de una columna dentro de la misma tabla
ALTER TABLE historico
    ADD CONSTRAINT ck_fecha_inicio_menor_finalizacion
        CHECK (fecha_inicio < fecha_fin);

