/* Ejercicio 1 */

-- a) Cómo debería implementar las Restricciones de Integridad Referencial (RIR) si se desea que
-- cada vez que se elimine un registro de la tabla PALABRA , también se eliminen los artículos
-- que la referencian en la tabla CONTIENE.
ALTER TABLE p5p1e1_contiene
    ADD CONSTRAINT fk_5p1e1_contiene_palabra
        FOREIGN KEY (idioma, cod_palabra)
            REFERENCES p5p1e1_palabra (idioma, cod_palabra)
            ON DELETE CASCADE;

ALTER TABLE p5p1e1_contiene
    DROP CONSTRAINT fk_5p1e1_contiene_palabra;

SELECT COUNT(*)
FROM p5p1e1_contiene
WHERE idioma = 'ES' AND cod_palabra = 2;

DELETE FROM p5p1e1_palabra
WHERE idioma = 'ES' AND cod_palabra = 2;

-- b)
-- b1 - para el caso restrict no nos permitira borrar una palabra la cual tenga una referencia en la tabla
-- intermedia

-- b2 - para el caso del set null romperiamos la integridad una de una clave primaria al intentar establecer un valor nulo
-- para el caso del set default podriamos establecer un valor por defecto que apunte a una palabra existente en dicha tabla
-- pero ante dos registros que sean actualizados o borrados el segundo set default fallaria al instante

/* Ejercicio 2
a) Indique el resultado de las siguientes operaciones, teniendo en cuenta las acciones
referenciales e instancias dadas. En caso de que la operación no se pueda realizar, indicar qué
regla/s entra/n en conflicto y cuál es la causa. En caso de que sea aceptada, comente el
resultado que produciría (NOTA: en cada caso considere el efecto sobre la instancia original de
la BD, los resultados no son acumulativos).

    b.1) delete from tp5_p1_ej2_proyecto where id_proyecto = 3;
    b.2) update tp5_p1_ej2_proyecto set id_proyecto = 7 where id_proyecto = 3;
    b.3) delete from tp5_p1_ej2_proyecto where id_proyecto = 1;
    b.4) delete from tp5_p1_ej2_empleado where tipo_empleado = ‘A’ and nro_empleado = 2;
    b.5) update tp5_p1_ej2_trabaja_en set id_proyecto = 3 where id_proyecto = 1;
    b.6) update tp5_p1_ej2_proyecto set id_proyecto = 5 where id_proyecto = 2;
*/

/*
b.1) Se elimina con exito ya que hay ninguna referencia sobre el proyecto con id = 3
b.2) Se actualiza con exito ya que no hay ninguna referencia que apunte al proyecto con id = 3
b.3) El delete no es permitido porque el proyecto 1 es referenciado en la tabla trabaja en con la regla on delete restrict
b.4) Deberia borrar el registro en la tabla padre propagando los siguientes cambios
    - Se borran todos los registros hijos que referencian a la FK del empleado en la tabla trabaja en por la regla on delete cascade
    - Se pone null en los campos de los registros que apunten a la FK del empleado en la tabla auspicio por la regla on delete set null, esto es valido porque la columna es nullable
b.5) Se ejecuta con exito ya que se cumplen las siguientes dos condiciones:
    - el registro con id proyecto 3 existe en la otra tabla
    - la pk compuesta genera un identificador unico
Si bien se puede realizar no es una buena practica ya que dicho registro intermedia representa una accion dentro del historial
y estariamos modificando un registro del cual se perdera la trazabilidad al modificar su PK, en la realidad lo correcto seria generar un nuevo
registro salvo que estemos intentando solucionar un typo
b.6) El update fallara:
    - Dentro de la tabla trabaja en los registros se actualizaran correctamente ya que se tiene on update cascade
    - Dentro de auspicio no se podra ya que el on update es restrict
El segundo punto hara que sea rechazado el update final
*/

update tp5_p1_ej2_proyecto set id_proyecto = 7 where id_proyecto = 3;

SELECT * FROM tp5_p1_ej2_proyecto;
SELECT * FROM tp5_p1_ej2_trabaja_en;
SELECT * FROM tp5_p1_ej2_auspicio;

-- Denegado por restricciones de integridad
delete from tp5_p1_ej2_proyecto where id_proyecto = 1;

-- Borra registros tabla intermedia trabaja en y set null en auspicio
delete from tp5_p1_ej2_empleado where tipo_empleado = 'A' and nro_empleado = 2;

update tp5_p1_ej2_trabaja_en set id_proyecto = 3 where id_proyecto = 1;

update tp5_p1_ej2_proyecto set id_proyecto = 5 where id_proyecto = 2;

/* Ejercicio 2
b) Indique el resultado de la siguiente operaciones justificando su elección:
    update auspicio set id_proyecto= 66, nro_empleado = 10
    where id_proyecto = 22
    and tipo_empleado = 'A'
    and nro_empleado = 5;
(suponga que existe la tupla asociada)

La operación se realizará con éxito única y exclusivamente si se cumplen estas tres condiciones simultáneamente:
- Integridad Referencial 1: Debe existir previamente un registro en la tabla padre PROYECTO con id_proyecto = 66.
- Integridad Referencial 2: Debe existir previamente un registro en la tabla padre EMPLEADO con la clave compuesta tipo_empleado = 'A' y nro_empleado = 10. (Ojo acá: como el UPDATE solo modificó el nro_empleado a 10, el tipo_empleado sigue siendo 'A' heredado del registro original).
- Integridad de Entidad (PK): Como id_proyecto forma parte de la Clave Primaria de AUSPICIO, al cambiarlo de 22 a 66, la nueva combinación (66, nombre_auspiciante) no debe existir previamente en la tabla AUSPICIO, o de lo contrario saltará un error de clave duplicada.

d) Indique cuáles de las siguientes operaciones serán aceptadas/rechazadas, según se considere
para las relaciones AUSPICIO-EMPLEADO y AUSPICIO-PROYECTO match: i) simple, ii)
parcial, o iii) full:
a. insert into Auspicio values (1, Dell , B, null);
b. insert into Auspicio values (2, Oracle, null, null);
c. insert into Auspicio values (3, Google, A, 3);
d. insert into Auspicio values (1, HP, null, 3);

match simple:
- a: El registro sera aceptado porque la FK contiene null en una parte
- b: El registro es aceptado porque contiene null y null donde las claves pueden serlo
- c: Sera aceptado siempre y cuando exista un empleado con PK tipo_emp A y nro emp 3 de lo contrario sera rechazado
- d: Sera aceptado el registro ya que se comporta como con el caso a

match parcial:
- a: El registro es aceptado siempre y cuando exista un empleado de tipo B
- b: El registro es aceptado ya que ambas partes son null
- c: El registro es aceptado siempre y cuando exista el empleado referenciado en la otra tabla
- d: El registro funciona siempre y cuando exista un empleado con id 3, la otra parte de la fk es omitida

match full:
- a: El registro es denegado ya que debe estar toda la FK o no deben estar las dos
- b: El registro es aceptado ya que hay ausencia de las dos partes
- c: El registro es aceptado siempre y cuando exista el empleado referenciado en la otra tabla
- d: El registro es denegado ya que deben estar ambas partes de la FK
*/

/*
 -- Ejercicio 3
 A) Tenemos dos restricciones que van hacia la misma tabla, una en cascada y otra restricta por lo que pueden ocurrir dos cosas
 - Borramos una ciudad desde la que se sale todos los registros intermedios seran borrados siempre y cuando dicha ciudad no funcione como destino
 porque habria choque de restricciones
 - Si borramos una ciudad origen que a su vez es destino en otras relaciones el RESTRICT tendra procedencia sobre el CASCADe
 RESTRICT ----> CASCADE

 B) No se puede establecer un valor nulo para una PRIMARY KEY por lo que la configuracion de las restricciones fallarian
 */


