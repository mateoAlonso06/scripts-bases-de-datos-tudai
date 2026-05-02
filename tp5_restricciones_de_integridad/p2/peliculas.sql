/* Ejercicio 2 */
-- A. Para cada tarea el sueldo máximo debe ser mayor que el sueldo mínimo.
ALTER TABLE tarea
    ADD CONSTRAINT ck_sueldo_maximo_mayor_minimo
        CHECK (sueldo_maximo > sueldo_minimo);


-- B. No puede haber más de 70 empleados en cada departamento.
-- RI de tabla porque empleado ya conoce el id del dpto (PK-compuesta)
ALTER TABLE empleado
    ADD CONSTRAINT ck_cantidad_empleados_max
        CHECK (NOT EXISTS(SELECT 1
                          FROM empleado e
                          GROUP BY e.id_departamento, e.id_distribuidor
                          HAVING COUNT(e.id_empleado) > 70));

-- C. Los empleados deben tener jefes que pertenezcan al mismo departamento.
ALTER TABLE empleado
    ADD CONSTRAINT ck_jefe_mismo_dpto_que_empleado
        CHECK (NOT EXISTS(SELECT 1
                          FROM empleado e
                                   JOIN empleado j ON e.id_jefe = j.id_empleado
                          WHERE e.id_departamento != j.id_departamento
                             OR e.id_distribuidor != j.id_distribuidor));

-- D. Todas las entregas, tienen que ser de películas de un mismo idioma.
--  RI global ya que necesito informacion de mas de una tabla
CREATE
ASSERTION
        ck_peliculas_entrega_mismo_idioma
        CHECK (NOT EXISTS(SELECT 1
                          FROM renglon_entrega re
                          JOIN pelicula p ON re.codigo_pelicula = p.codigo_pelicula
                          GROUP BY re.nro_entrega
                          HAVING COUNT(DISTINCT p.idioma) > 1
                          ));

-- E. No pueden haber más de 10 empresas productoras por ciudad.
-- RI de tabla ya que involucra informacion de una unica tabla
ALTER TABLE empresa_productora
    ADD CONSTRAINT ck_tope_empresas_por_ciudad
        CHECK (NOT EXISTS(SELECT 1
                          FROM empresa_productora e
                          GROUP BY e.id_ciudad
                          HAVING COUNT(e.codigo_productora) > 10));

-- F. Para cada película, si el formato es 8mm, el idioma tiene que ser francés.
-- RI de tupla ya que involucra dos columnas de la misma tabla
ALTER TABLE pelicula
    ADD CONSTRAINT ck_formato_8mm_idioma_frances
        CHECK (formato <> '8mm' OR idioma = 'Francés')

-- G. El teléfono de los distribuidores Nacionales debe tener la misma característica que la de su
-- distribuidor mayorista.
-- RI global
CREATE
ASSERTION ck_misma_caracteristica_dn_di
       CHECK(NOT EXISTS(
            SELECT 1
            FROM distribuidor d
            JOIN nacional n ON d.id_distribuidor = n.id_distribuidor
            JOIN distribuidor idi ON n.id_distrib_mayorista = idi.id_distribuidor
            WHERE SUBSTRING(d.telefono, 1, 3) != SUBSTRING(idi.telefono, 1, 3)
       ));

