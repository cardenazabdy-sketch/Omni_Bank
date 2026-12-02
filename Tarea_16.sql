WITH resumen_mensual AS (
    SELECT 
        account_id,
        DATE_TRUNC('month', tx_timestamp) AS mes_observado,
        SUM(amount) AS volumen_mensual,
        COUNT(*) AS total_eventos_mes
    FROM transactions
    GROUP BY account_id, DATE_TRUNC('month', tx_timestamp)
)
SELECT 
    account_id,
    mes_observado,
    volumen_mensual,
    total_eventos_mes,
    -- Mes observado previo dentro de la misma cuenta
    LAG(mes_observado) OVER (
        PARTITION BY account_id 
        ORDER BY mes_observado ASC
    ) AS mes_anterior_observado,
    -- Volumen del mes observado previo
    LAG(volumen_mensual) OVER (
        PARTITION BY account_id 
        ORDER BY mes_observado ASC
    ) AS volumen_mes_anterior,
    -- Diferencia absoluta frente al mes anterior observado
    volumen_mensual - LAG(volumen_mensual) OVER (
        PARTITION BY account_id 
        ORDER BY mes_observado ASC
    ) AS variacion_volumen
FROM resumen_mensual
ORDER BY account_id, mes_observado ASC;
-- Consulta de control: Conteo de grupos por mes calendario
SELECT 
    DATE_TRUNC('month', tx_timestamp) AS mes_observado,
    COUNT(DISTINCT account_id) AS cuentas_con_actividad,
    COUNT(*) AS eventos_totales_mes,
    SUM(amount) AS volumen_total_mes
FROM transactions
GROUP BY DATE_TRUNC('month', tx_timestamp)
ORDER BY mes_observado ASC;
