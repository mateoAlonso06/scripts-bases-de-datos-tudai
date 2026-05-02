-- 1.1. Listar todas las películas que poseen entregas de películas de idioma inglés durante
-- el año 2006. (P)
SELECT p.*
FROM pelicula p
WHERE idioma = 'Inglés'
  AND p.codigo_pelicula IN (SELECT re.codigo_pelicula
                            FROM renglon_entrega re
                                     JOIN entrega e ON re.nro_entrega = e.nro_entrega
                            WHERE EXTRACT(YEAR FROM e.fecha_entrega) = 2006);

-- 1.2. Indicar la cantidad de películas que han sido entregadas en 2006 por un distribuidor
-- nacional. Trate de resolverlo utilizando ensambles.(P)

-- resultado: 15683
SELECT SUM(re.cantidad) AS cantidad_peliculas_entregadas
FROM renglon_entrega re
         JOIN entrega e USING (nro_entrega)
         JOIN distribuidor d USING (id_distribuidor)
WHERE d.tipo = 'N'
  AND EXTRACT(YEAR FROM e.fecha_entrega) = 2006;

SELECT SUM(re.cantidad) AS cantidad_peliculas_entregadas
FROM renglon_entrega re
WHERE re.nro_entrega IN (SELECT e.nro_entrega
                         FROM entrega e
                                  JOIN distribuidor d USING (id_distribuidor)
                         WHERE re.nro_entrega = e.nro_entrega
                           AND EXTRACT(YEAR FROM e.fecha_entrega) = 2006
                           AND d.tipo = 'N');


-- 1.3. Indicar los departamentos que no posean empleados cuya diferencia de sueldo
-- máximo y mínimo (asociado a la tarea que realiza) no supere el 40% del sueldo máximo.
-- (P) (Probar con 10% para que retorne valores)

SELECT d.id_departamento, d.id_distribuidor, d.nombre
FROM departamento d
WHERE NOT EXISTS(SELECT 1
                 FROM empleado e
                          JOIN tarea t ON e.id_tarea = t.id_tarea
                 WHERE d.id_departamento = e.id_departamento
                   AND d.id_distribuidor = e.id_distribuidor
                   AND (t.sueldo_maximo - t.sueldo_minimo) <= (t.sueldo_maximo * 0.10));

-- 1.4. Liste las películas que nunca han sido entregadas por un distribuidor nacional.(P)
SELECT p.codigo_pelicula, p.titulo
FROM pelicula p
WHERE NOT EXISTS(SELECT 1
                 FROM renglon_entrega re
                          JOIN entrega e USING (nro_entrega)
                          JOIN distribuidor d USING (id_distribuidor)
                 WHERE re.codigo_pelicula = p.codigo_pelicula
                   AND d.tipo = 'N');

-- 1.5. Determinar los jefes que poseen personal a cargo y cuyos departamentos (los del
-- jefe) se encuentren en la Argentina.

SELECT j.id_empleado, j.apellido, j.nombre
FROM empleado j
         JOIN departamento d ON j.id_departamento = d.id_departamento AND j.id_distribuidor = d.id_distribuidor
         JOIN ciudad c USING (id_ciudad)
         JOIN pais p USING (id_pais)
WHERE p.nombre_pais = 'ARGENTINA'
  AND EXISTS(SELECT 1
             FROM empleado e
             WHERE e.id_jefe = j.id_empleado);

-- 1.6. Liste el apellido y nombre de los empleados que pertenecen a aquellos
-- departamentos de Argentina y donde el jefe de departamento posee una comisión de más
-- del 10% de la que posee su empleado a cargo.

SELECT e.apellido, e.nombre
FROM empleado e
         JOIN departamento d ON e.id_departamento = d.id_departamento AND e.id_distribuidor = d.id_distribuidor
         JOIN ciudad c USING (id_ciudad)
         JOIN pais p USING (id_pais)
WHERE p.nombre_pais = 'ARGENTINA'
  AND (SELECT j.porc_comision
       FROM empleado j
       WHERE d.jefe_departamento = j.id_empleado) > (e.porc_comision * 1.1);


-- 1.7. Indicar la cantidad de películas entregadas a partir del 2010, por género.
SELECT p.genero, SUM(re.cantidad) AS cantidad_pel_entregadas
FROM pelicula p
         JOIN renglon_entrega re USING (codigo_pelicula)
WHERE EXISTS(SELECT 1
             FROM entrega e
             WHERE re.nro_entrega = e.nro_entrega
               AND EXTRACT(YEAR FROM fecha_entrega) > 2010)
GROUP BY p.genero
ORDER BY 2;

-- 1.8. Realizar un resumen de entregas por día, indicando el video club al cual se le
-- realizó la entrega y la cantidad entregada. Ordenar el resultado por fecha.

SELECT e.fecha_entrega, e.id_video, SUM(re.cantidad) AS cantidad_entregada
FROM entrega e
         JOIN renglon_entrega re USING (nro_entrega)
GROUP BY e.fecha_entrega, e.id_video
ORDER BY 1;

SELECT e.fecha_entrega,
       e.id_video,
       (SELECT SUM(r.cantidad)
        FROM renglon_entrega r
        WHERE r.nro_entrega IN (SELECT e2.nro_entrega
                                FROM entrega e2
                                WHERE e2.fecha_entrega = e.fecha_entrega
                                  AND e2.id_video = e.id_video)) AS cantidad_entregada
FROM entrega e
GROUP BY e.fecha_entrega, e.id_video
ORDER BY e.fecha_entrega;

-- 1.9. Listar, para cada ciudad, el nombre de la ciudad y la cantidad de empleados
-- mayores de edad que desempeñan tareas en departamentos de la misma y que posean al
-- menos 30 empleados.

SELECT d.id_ciudad,
       c.nombre_ciudad,
       COUNT(e.id_empleado) AS cantidad_mayores
FROM departamento d
         JOIN ciudad c USING (id_ciudad)
         JOIN empleado e ON d.id_departamento = e.id_departamento AND d.id_distribuidor = e.id_distribuidor
WHERE (SELECT COUNT(*)
       FROM empleado total_emp
       WHERE total_emp.id_departamento = d.id_departamento
         AND total_emp.id_distribuidor = d.id_distribuidor) >= 30
AND e.fecha_nacimiento <= (CURRENT_DATE - INTERVAL '18' YEAR)
GROUP BY d.id_ciudad, c.nombre_ciudad;