/* PRACTICO CONSULTAS SQL PARTE 1 */

-- Ejercicio 1
SELECT id_institucion, nombre_institucion
FROM institucion
WHERE nombre_institucion LIKE 'FUNDACION%';

-- Ejercicio 5
SELECT apellido, id_tarea
FROM voluntario
WHERE id_coordinador IS NULL;

-- Ejercicio 9
SELECT apellido || ' ' || nombre AS "Apellido y nombre", e_mail as "Direccion de email"
FROM voluntario
WHERE telefono LIKE '+51%';

-- Ejercicio 11
SELECT MIN(horas_aportadas) AS min_horas,
       MAX(horas_aportadas) AS max_horas,
       ROUND(AVG(horas_aportadas), 2) AS prom_horas
FROM voluntario
WHERE EXTRACT(YEAR FROM fecha_nacimiento) >= 1990;

-- Ejercicio 15
SELECT EXTRACT(MONTH FROM fecha_nacimiento) AS mes, COUNT(*) AS cantidad_cumplianios
FROM voluntario
GROUP BY EXTRACT(MONTH FROM fecha_nacimiento)
ORDER BY mes;

-- Ejercicio 16
SELECT id_institucion, COUNT(nro_voluntario) AS cantidad_voluntarios
FROM voluntario
GROUP BY id_institucion
ORDER BY 2 DESC LIMIT 2;

-- Ejercicio 16
SELECT id_institucion, nombre
FROM voluntario
GROUP BY id_institucion, nombre;