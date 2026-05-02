-- Ejercicio 1
SELECT codigo_pelicula
FROM pelicula p
WHERE idioma = 'Inglés'
  AND codigo_pelicula IN (SELECT r.codigo_pelicula
                          FROM renglon_entrega r
                                   JOIN unc_esq_peliculas.entrega e on r.nro_entrega = e.nro_entrega
                          WHERE extract(YEAR FROM e.fecha_entrega) = 2006);

-- Ejercicio 2
SELECT SUM(r.cantidad) AS cantidad_peliculas
FROM pelicula p
         JOIN renglon_entrega r USING (codigo_pelicula)
         JOIN unc_esq_peliculas.entrega e USING (nro_entrega)
         JOIN distribuidor d USING (id_distribuidor)
WHERE d.tipo = 'N'
  AND EXTRACT(YEAR FROM e.fecha_entrega) = 2006;

-- Ejercicio 3
SELECT d.id_departamento, d.id_distribuidor, d.nombre
FROM departamento d
WHERE NOT EXISTS(SELECT 1
                 FROM empleado e
                          JOIN tarea t ON e.id_tarea = t.id_tarea
                 WHERE d.id_departamento = e.id_departamento
                   AND d.id_distribuidor = e.id_distribuidor
                   AND (t.sueldo_maximo - t.sueldo_minimo) <= (t.sueldo_maximo * 0.10));

SELECT e.id_empleado
FROM empleado e
         JOIN tarea t ON e.id_tarea = t.id_tarea
WHERE (t.sueldo_maximo - t.sueldo_minimo) <= (t.sueldo_maximo * 0.10);

-- Ejercicio 4
SELECT p.codigo_pelicula, p.titulo
FROM pelicula p
WHERE p.codigo_pelicula NOT IN (SELECT r.codigo_pelicula
                                FROM renglon_entrega r
                                         JOIN entrega e on r.nro_entrega = e.nro_entrega
                                         JOIN distribuidor d on e.id_distribuidor = d.id_distribuidor
                                WHERE d.tipo = 'N');

-- Ejercicio 5
SELECT DISTINCT e.id_empleado, e.nombre
FROM empleado e
WHERE e.id_departamento IN (SELECT d.id_departamento
                            FROM departamento d
                                     JOIN ciudad c USING (id_ciudad)
                                     JOIN pais p USING (id_pais)
                            WHERE p.nombre_pais = 'ARGENTINA')
  AND EXISTS (SELECT 1
              FROM empleado e2
              WHERE e2.id_jefe = e.id_empleado);

-- Ejercicio 6
SELECT e.apellido, e.nombre, e.id_departamento, d.nombre
FROM empleado e
         JOIN departamento d ON e.id_departamento = d.id_departamento AND e.id_distribuidor = d.id_distribuidor
         JOIN ciudad c ON d.id_ciudad = c.id_ciudad
         JOIN pais p ON c.id_pais = p.id_pais
WHERE p.nombre_pais = 'ARGENTINA' -- Hasta aca tenes todos los empleados de los dptos en Argentina
  AND EXISTS(SELECT 1
             FROM empleado j
             WHERE j.id_empleado = d.jefe_departamento
               AND j.porc_comision > (e.porc_comision * 1.10) -- Comparo el % de comision con el empleado de fuera de la subquery
);

-- Ejercicio 7
SELECT p.genero, COUNT(r.cantidad) AS cantidad_pel_entregadas
FROM pelicula p
         JOIN renglon_entrega r ON r.codigo_pelicula = p.codigo_pelicula
WHERE r.nro_entrega IN
      (SELECT e.nro_entrega
       FROM unc_esq_peliculas.entrega e
       WHERE EXTRACT(YEAR FROM fecha_entrega) >= 2010)
GROUP BY p.genero;

-- Ejercicio 8
SELECT e.fecha_entrega                                         as fecha_entrega,
       e.id_video                                              as videoclub,
       (SELECT SUM(r.nro_entrega)
        FROM renglon_entrega r
        WHERE r.nro_entrega IN (SELECT e2.nro_entrega
                                FROM entrega e2
                                WHERE e2.fecha_entrega = e.fecha_entrega
                                  AND e2.id_video = e.id_video)) AS cantidad_entregas
FROM entrega e
JOIN renglon_entrega r USING (nro_entrega)
GROUP BY e.fecha_entrega, e.id_video;

-- Ejercicio 9
SELECT (SELECT c.nombre_ciudad
        FROM ciudad c
        WHERE c.id_ciudad = d.id_ciudad) AS nombre_ciudad,
        COUNT(e.id_empleado) AS cantidad_empleados
FROM empleado e
         JOIN
     departamento d ON e.id_departamento = d.id_departamento AND e.id_distribuidor = d.id_distribuidor
WHERE e.fecha_nacimiento <= (CURRENT_DATE - INTERVAL '18' YEAR)
GROUP BY d.id_ciudad
HAVING COUNT(e.id_empleado) >= 30;
