/* CONSULTAS SQL PARTE 1 ESQUEMA PELICULAS */
-- Ejercicio 2
SELECT id_distribuidor, id_departamento, nombre
FROM departamento
ORDER BY departamento.id_departamento DESC;

-- Ejercicio 3
SELECT nombre, apellido, telefono
FROM empleado
WHERE id_tarea = '7231'
ORDER BY apellido, nombre;

-- Ejercicio 4
SELECT apellido, id_empleado
FROM empleado
WHERE porc_comision iS NULL;

-- Ejercicio 6
SELECT *
FROM distribuidor
WHERE telefono IS NULL;

-- Ejercicio 7
SELECT apellido, nombre, e_mail
FROM empleado
WHERE e_mail LIKE '%gmail%'
AND sueldo > 1000;

-- Ejercicio 8
SELECT DISTINCT COUNT(DISTINCT id_tarea)
FROM empleado;

-- Ejercicio 10
SELECT nombre || ', ' || apellido, TO_CHAR(fecha_nacimiento, 'DD/MM') as "Día y Mes"
FROm empleado
ORDER BY EXTRACT(MONTH FROM fecha_nacimiento),
EXTRACT(DAY FROM fecha_nacimiento);

-- Ejercicio 12
SELECT idioma, COUNT(codigo_pelicula) AS cantidad_peliculas
FROM pelicula
GROUP BY idioma
ORDER by idioma;

-- Ejercicio 13
SELECT id_departamento, COUNT(id_empleado) AS cantidad_empleados
FROM empleado
GROUP BY id_departamento, id_distribuidor
ORDER BY id_departamento, id_distribuidor;

-- Ejercicio 14
SELECT codigo_pelicula, COUNT(*) AS cantidad_entregas
FROM renglon_entrega
GROUP BY codigo_pelicula
HAVING COUNT(nro_entrega) BETWEEN 3 AND 5;

-- Ejercicio 17
SELECT id_ciudad, COUNT(*) AS cantidad_departamentos
FROM departamento
GROUP BY id_ciudad
HAVING COUNT(id_departamento) > 1;

-- Ejercicio 18
SELECT id_distribuidor, COUNT(*) AS cantidad_dptos
FROM departamento
GROUP BY id_distribuidor
HAVING COUNT(id_departamento) > 3;

-- Ejercicio 19
SELECT id_jefe, COUNT(id_empleado)
FROM empleado
GROUP BY id_jefe

-- Ejercicio 20
SELECT id_departamento, AVG(COALESCE(sueldo, 0))
FROM empleado e
GROUP BY id_departamento
HAVING AVG(COALESCE(sueldo, 0)) > 4500;



