/*
    Muestre, para cada institución, su nombre y la cantidad de voluntarios que realizan
    aportes. Ordene el resultado por nombre de institución.
 */
 -- Ejercicio 1
SELECT i.nombre_institucion,
       (SELECT COUNT(v.nro_voluntario)
        FROM voluntario v
        WHERE v.horas_aportadas IS NOT NULL
        AND v.id_institucion = i.id_institucion) AS "cantidad voluntarios que aportan horas"
FROM institucion i
ORDER BY 1;

/*
    Determine la cantidad de coordinadores en cada país, agrupados por nombre de
    país y nombre de continente. Etiquete la primer columna como &#39;Número de coordinadores&#39;
*/
-- Ejercicio 2
SELECT (SELECT COUNT(DISTINCT v.id_coordinador) -- Es necesario el distinct ya que historico puede contener el mismo coordinador muchas veces
        FROM direccion d
        JOIN institucion i ON d.id_direccion = i.id_direccion
        JOIN historico h ON i.id_institucion = h.id_institucion
        JOIN voluntario v ON h.nro_voluntario = v.id_coordinador
        WHERE d.id_pais = p.id_pais
        ) AS "Numero de coordinadores",
    p.nombre_pais,
    c.nombre_continente
FROM pais p
JOIN continente c ON p.id_continente = c.id_continente
GROUP BY p.id_pais, p.nombre_pais, c.id_continente, c.nombre_continente;

SELECT COUNT(*)
FROM voluntario v
JOIN historico h ON v.id_coordinador = h.nro_voluntario
JOIN institucion i ON h.id_institucion = i.id_institucion
JOIN direccion d ON i.id_direccion = d.id_direccion
JOIN pais p ON d.id_pais = p.id_pais
WHERE p.nombre_pais = 'Estados Unidos';

/*
    Escriba una consulta para mostrar el apellido, nombre y fecha de nacimiento de cualquier
    voluntario que trabaje en la misma institución que el Sr. de apellido Zlotkey.
    Excluya del resultado a Zlotkey.
*/

-- Ejercicio 3
SELECT v.nombre, v.apellido, v.fecha_nacimiento
FROM voluntario v
WHERE v.id_institucion IN
        (SELECT v2.id_institucion
        FROM voluntario v2
        WHERE v2.apellido = 'Zlotkey'
        )
AND v.apellido <> 'Zlotkey';

/*
    2.4. Cree una consulta para mostrar los números de voluntarios y los apellidos de todos
    los voluntarios cuya cantidad de horas aportadas sea mayor que la media de las horas
    aportadas. Ordene los resultados por horas aportadas en orden ascendente.
*/
-- Ejercicio 4
SELECT v.nro_voluntario, v.apellido
FROM voluntario v
WHERE v.horas_aportadas >= (
    SELECT AVG(v2.horas_aportadas)
    FROM voluntario v2
)
ORDER BY v.horas_aportadas;