-- A. Los descuentos en las ventas son porcentajes y deben estar entre 0 y 100.
-- RI de atributo porque evaluamos que un solo campo cumpla ciertos rangos
ALTER TABLE p5p2e5_venta
    ADD CONSTRAINT ck_rango_porcentaje_aceptado
        CHECK (descuento BETWEEN 0 AND 100);

-- B. Los descuentos realizados en fechas de liquidación deben superar el 30%.
-- RI global porque involucra la informacion de varias tablas
CREATE
ASSERTION ck_fecha_liquidacion_monto
       CHECK(NOT EXISTS(
            SELECT 1
            FROM venta v
            JOIN fecha_liq l
            ON EXTRACT(MONTH FROM v.fecha) = l.mes_liq
            AND EXTRACT(DAY FROM v.fecha) BETWEEN l.dia_liq AND (l.dia_liq + l.cant_dias)
            WHERE v.descuento <= 30
       ));

-- C. Las liquidaciones de Julio y Diciembre no deben superar los 5 días.
-- RI de tupla ya que evaluamos condiciones entre varias columnas
ALTER TABLE p5p2e5_fecha_liq
    ADD CONSTRAINT ck_dias_tope_liqu_julio_diciembre
        CHECK ((mes_liq <> 7 AND mes_liq <> 12) OR cant_dias <= 5)

-- D. Las prendas de categoría ‘oferta’ no tienen descuentos.
-- RI global porque involucra cruce de tablas
CREATE
ASSERTION ck_prendas_en_oferta_no_tienen_descuento
       CHECK(NOT EXISTS(
           SELECT 1
           FROM venta v
           JOIN prenda p ON v.id_prenda = p.id_prenda
           WHERE p.categoria = 'oferta' AND v.descuento > 0
       ));

