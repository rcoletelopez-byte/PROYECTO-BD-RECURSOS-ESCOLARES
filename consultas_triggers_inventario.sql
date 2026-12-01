USE sigre;

-- -----------------------------------------------------------------------------
-- 1. CONSULTAS DEL MÓDULO DE INVENTARIO
-- -----------------------------------------------------------------------------

-- CONSULTA 1 (RC-03.3 / RN-04): Artículos que necesitan reposición o están sin unidades
SELECT nombre,
       ubicacion,
       stockActual,
       stockMinimo,
       stockMinimo - stockActual AS unidadesHastaMinimo,
       estadoArticulo
FROM articulos
WHERE estadoArticulo <> 'Cantidad Adecuada'
ORDER BY unidadesHastaMinimo DESC;

-- CONSULTA 2 (RC-03.4): Listado completo de inventario agrupado/ordenado por ubicación física
SELECT ubicacion,
       categoria,
       nombre,
       stockActual,
       stockMinimo,
       estadoArticulo
FROM articulos
ORDER BY ubicacion ASC, categoria ASC, nombre ASC;

-- CONSULTA 3: Resumen estadístico por categoría
SELECT categoria,
       COUNT(*) AS numArticulos,
       SUM(stockActual) AS unidadesTotales,
       SUM(estadoArticulo = 'Requiere Reposicion') AS requierenReposicion,
       SUM(estadoArticulo = 'Sin Unidades') AS sinUnidades,
       ROUND(100 * SUM(estadoArticulo <> 'Cantidad Adecuada') / COUNT(*), 1) AS pctProblemas
FROM articulos
GROUP BY categoria
ORDER BY pctProblemas DESC;

-- CONSULTA 4: Gasto total y precio medio por proveedor (incluyendo proveedores sin pedidos)
SELECT p.nombre AS proveedor,
       COUNT(pc.oidPc) AS numPedidos,
       IFNULL(SUM(pc.precio), 0) AS gastoTotal,
       IFNULL(SUM(pc.unidades), 0) AS unidadesPedidas,
       IFNULL(ROUND(SUM(pc.precio) / NULLIF(SUM(pc.unidades), 0), 2), 0.00) AS precioMedioUnidad
FROM proveedores p
LEFT JOIN pedidosCompra pc ON pc.oidPr = p.oidPr
GROUP BY p.oidPr, p.nombre
ORDER BY gastoTotal DESC;

-- CONSULTA 5: Situación de pedidos en curso para artículos bajo mínimos
SELECT a.nombre,
       a.stockActual,
       a.stockMinimo,
       ped.ultimoPedido,
       ent.ultimaEntrada,
       CASE
           WHEN ped.ultimoPedido IS NULL THEN 'SIN PEDIDO: hay que pedir'
           WHEN ent.ultimaEntrada IS NULL OR ped.ultimoPedido > ent.ultimaEntrada
                THEN 'Pedido pendiente de recibir'
           ELSE 'Pedido ya recibido, sigue bajo mínimos'
       END AS situacion
FROM articulos a
LEFT JOIN (
    SELECT oidAr, MAX(fechaPedido) AS ultimoPedido
    FROM pedidosCompra
    GROUP BY oidAr
) ped ON ped.oidAr = a.oidAr
LEFT JOIN (
    SELECT oidAr, MAX(fecha) AS ultimaEntrada
    FROM movimientosStock
    WHERE tipoMvto = 'Entrada'
    GROUP BY oidAr
) ent ON ent.oidAr = a.oidAr
WHERE a.stockActual <= a.stockMinimo
ORDER BY (ped.ultimoPedido IS NULL) DESC, a.nombre;

-- CONSULTA 6: Auditoría de integridad (stock guardado vs. recalculado desde histórico)
-- Si los triggers han mantenido correctamente el inventario, devuelve 0 filas.
SELECT a.oidAr,
       a.nombre,
       a.stockActual AS stockGuardado,
       IFNULL(SUM(CASE m.tipoMvto
                    WHEN 'Entrada' THEN  m.cantidad
                    WHEN 'Salida'  THEN -m.cantidad
                    WHEN 'Baja'    THEN -m.cantidad
                    ELSE 0
                  END), 0) AS stockRecalculado
FROM articulos a
LEFT JOIN movimientosStock m ON m.oidAr = a.oidAr
GROUP BY a.oidAr, a.nombre, a.stockActual
HAVING stockGuardado <> stockRecalculado;


-- =============================================================================
-- 2. PRUEBAS DE REGLAS DE NEGOCIO Y PROCEDIMIENTOS (DESCOMENTAR UNA A UNA)
-- =============================================================================

-- Comprobación general del estado tras el poblado:
-- SELECT @alertaStock AS ultimaAlertaTrasCarga;
-- SELECT oidAr, nombre, stockActual, estadoArticulo FROM articulos;

-- 1. RC-03.2 (trgMovimientosStockBi): Intentar sacar unidades de un artículo agotado (Tizas, oidAr = 7) -> ERROR 45000
-- INSERT INTO movimientosStock (fecha, tipoMvto, cantidad, motivo, oidAr)
-- VALUES ('2026-11-12', 'Salida', 1, 'Prueba stock insuficiente', 7);

-- 2. RN-04 (trgArticulosBu - SinStock): Llevar las cuerdas de saltar (oidAr = 3, stock 3) a 0 unidades
-- INSERT INTO movimientosStock (fecha, tipoMvto, cantidad, motivo, oidAr)
-- VALUES ('2026-11-12', 'Baja', 3, 'Prueba agotamiento stock', 3);
-- SELECT @alertaStock AS alertaGenerada;

-- 3. RN-04 (trgArticulosBu - StockBajo): Folios (oidAr = 4, stock 40, mínimo 15)
-- Sacar 20 -> queda 20 ('Cantidad Adecuada', sin alerta)
-- INSERT INTO movimientosStock (fecha, tipoMvto, cantidad, motivo, oidAr)
-- VALUES ('2026-11-12', 'Salida', 20, 'Prueba consumo normal', 4);
-- SELECT @alertaStock AS alertaGenerada;
-- Sacar 5 más -> queda 15 (<= mínimo), pasa a 'Requiere Reposicion' y activa @alertaStock
-- INSERT INTO movimientosStock (fecha, tipoMvto, cantidad, motivo, oidAr)
-- VALUES ('2026-11-12', 'Salida', 5, 'Prueba umbral minimo', 4);
-- SELECT @alertaStock AS alertaGenerada;

-- 4. RN-04 por modificación del umbral mínimo en Probetas (oidAr = 14, stock 15)
-- UPDATE articulos SET stockMinimo = 20 WHERE oidAr = 14;
-- SELECT @alertaStock AS alertaGenerada;

-- 5. Cursor de reparación (pRecalcularStock): simular descuadre manual y repararlo
-- UPDATE articulos SET stockActual = 100 WHERE oidAr = 2;
-- CALL pRecalcularStock(); -- Devuelve articulosCorregidos = 1
-- SELECT oidAr, nombre, stockActual FROM articulos WHERE oidAr = 2; -- Vuelve a 12