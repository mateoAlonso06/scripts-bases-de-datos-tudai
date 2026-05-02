CREATE TABLE distribuidor_nac
(
    id_distribuidor      numeric(5, 0)          NOT NULL,
    nombre               character varying(80)  NOT NULL,
    direccion            character varying(120) NOT NULL,
    telefono             character varying(20),
    nro_inscripcion      numeric(8, 0)          NOT NULL,
    encargado            character varying(60)  NOT NULL,
    id_distrib_mayorista numeric(5, 0),
    CONSTRAINT pk_distribuidorNac PRIMARY KEY (id_distribuidor)
);

-- Ejercicio 1
INSERT INTO distribuidor_nac
SELECT d.id_distribuidor,
       d.nombre,
       d.direccion,
       d.telefono,
       n.nro_inscripcion,
       n.encargado,
       n.id_distrib_mayorista
FROM distribuidor d
         JOIN nacional n USING (id_distribuidor)
WHERE d.tipo = 'N';

SELECT *
FROM distribuidor_nac;

-- Ejercicio 2
ALTER TABLE distribuidor_nac
    ADD COLUMN codigo_pais varchar(5) NULL;


-- Ejercicio 3
UPDATE distribuidor_nac dn
SET codigo_pais = i.codigo_pais
FROM internacional i
WHERE dn.id_distrib_mayorista = i.id_distribuidor;

-- Ejercicio 4
DELETE FROM distribuidor_nac
WHERE id_distrib_mayorista iS NULL;