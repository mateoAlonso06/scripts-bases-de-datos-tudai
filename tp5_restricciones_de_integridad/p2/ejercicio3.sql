-- A. Controlar que las nacionalidades sean Argentina, Español, Ingles, Aleman, Chilena
ALTER TABLE p5p2e3_articulo
    ADD CONSTRAINT ck_nacionalidad_en
        CHECK (nacionalidad IN ('Argentina', 'Español', 'Inglés', 'Alemán', 'Chilena'));

INSERT INTO p5p2e3_articulo (id_articulo, titulo, autor, fecha_publicacion, nacionalidad)
VALUES (1, 'example', 'mateo', CURRENT_DATE, 'Argentina');

-- B. Para las fechas de publicaciones se debe considerar que sean fechas posteriores o iguales al 2010.
ALTER TABLE p5p2e3_articulo
    ADD CONSTRAINT ck_fechas_posteriores_o_igual_2010
        CHECK (EXTRACT(YEAR FROM fecha_publicacion) >= 2010);

-- C. Cada palabra clave puede aparecer como máximo en 5 artículos.
ALTER TABLE p5p2e3_contiene
    ADD CONSTRAINT ck_max_cantidad_articulos
        CHECK (NOT EXISTS(SELECT 1
                          FROM p5p2e3_contiene c
                          GROUP BY c.cod_palabra, c.idioma
                          HAVING COUNT(c.id_articulo) > 5));

-- D. Sólo los autores argentinos pueden publicar artículos que contengan más de 10 palabras
-- claves, pero con un tope de 15 palabras, el resto de los autores sólo pueden publicar
-- artículos que contengan hasta 10 palabras claves.

-- RI global
CREATE
ASSERTION p5p2e3_contiene ck_max_cant_palabras_articulo
        CHECK (NOT EXISTS(SELECT 1
                          FROM p5p2e3_contiene c
                                   JOIN p5p2e3_articulo a ON c.id_articulo = a.id_articulo
                          GROUP BY c.id_articulo, a.nacionalidad
                          HAVING (a.nacionalidad <> 'Argentina' AND COUNT(c.cod_palabra > 10))
                              OR (a.nacionalidad = 'Argentina' AND COUNT(c.cod_palabra) > 15)));

SELECT c.cod_palabra, COUNT(c.id_articulo)
FROM p5p2e3_contiene c
GROUP BY c.cod_palabra;

INSERT INTO p5p2e3_palabra (idioma, cod_palabra, descripcion)
VALUES ('ES', 1, 'example');
INSERT INTO p5p2e3_palabra (idioma, cod_palabra, descripcion)
VALUES ('ES', 2, 'example 2');
INSERT INTO p5p2e3_contiene (id_articulo, idioma, cod_palabra)
VALUES (1, 'ES', 1);
INSERT INTO p5p2e3_contiene (id_articulo, idioma, cod_palabra)
VALUES (1, 'ES', 2);

SELECT *
FROM p5p2e3_contiene
         JOIN p5p2e3_articulo a USING (id_articulo);

SELECT COUNT(c.cod_palabra)
FROM p5p2e3_contiene c
GROUP BY c.id_articulo;
