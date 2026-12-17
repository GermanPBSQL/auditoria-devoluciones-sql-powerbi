sql
CREATE OR REPLACE VIEW VW_AUDITORIA_MAESTRA AS
WITH ANALISIS_DEVOLUCIONES AS (
    SELECT 
        d.ID_DEVOLUCION,
        d.ID_TRANSACCION_ORIGINAL,
        s.ID_SUCURSAL,
        s.NOMBRE_SUCURSAL,
        s.LOCALIDAD,
        a.NOMBRE_ARTICULO,
        a.CATEGORIA,
        a.PRECIO AS PRECIO_CATALOGO,
        d.MONTO_DEVUELTO,
        t.FECHA_HORA AS FECHA_COMPRA,
        d.FECHA_HORA_DEV,
        d.MOTIVO,
        CASE WHEN d.MONTO_DEVUELTO > a.PRECIO THEN 1 ELSE 0 END AS flag_monto,
        CASE WHEN d.FECHA_HORA_DEV < t.FECHA_HORA THEN 1 ELSE 0 END AS flag_fecha,
        CASE WHEN EXTRACT(HOUR FROM d.FECHA_HORA_DEV) NOT BETWEEN 8 AND 22 THEN 1 ELSE 0 END AS flag_horario,
        CASE WHEN COUNT(*) OVER(PARTITION BY d.ID_TRANSACCION_ORIGINAL, d.ID_ARTICULO) > 1 THEN 1 ELSE 0 END AS flag_duplicado
    FROM DEVOLUCIONES d
    JOIN SUCURSALES s ON d.ID_SUCURSAL = s.ID_SUCURSAL
    JOIN ARTICULOS a ON d.ID_ARTICULO = a.ID_ARTICULOS
    JOIN TRANSACCIONES t ON d.ID_TRANSACCION_ORIGINAL = t.ID_TRANSACCIONES
    WHERE d.ESTADO = 'Aprobada'
)
SELECT 
    ID_DEVOLUCION,
    ID_TRANSACCION_ORIGINAL,
    NOMBRE_SUCURSAL,
    LOCALIDAD,
    NOMBRE_ARTICULO,
    CATEGORIA,
    PRECIO_CATALOGO,
    MONTO_DEVUELTO,
    FECHA_COMPRA,
    FECHA_HORA_DEV,
    MOTIVO,
    (flag_monto + flag_fecha + flag_horario + flag_duplicado) AS CANTIDAD_ALERTAS,
    CASE 
        WHEN (flag_monto + flag_fecha + flag_horario + flag_duplicado) >= 2 THEN 'Riesgo Crítico'
        WHEN (flag_monto + flag_fecha + flag_horario + flag_duplicado) = 1 THEN 'Riesgo Alto'
        ELSE 'Normal'
    END AS NIVEL_RIESGO,
    COALESCE(NULLIF(CONCAT_WS(' | ',
        CASE WHEN flag_monto = 1 THEN 'Monto mayor al precio' END,
        CASE WHEN flag_fecha = 1 THEN 'Devolución anterior a compra' END,
        CASE WHEN flag_horario = 1 THEN 'Horario de madrugada' END,
        CASE WHEN flag_duplicado = 1 THEN 'Transacción duplicada' END
    ), ''), 'Sin anomalías') AS DETALLE_ANOMALIAS
FROM ANALISIS_DEVOLUCIONES;