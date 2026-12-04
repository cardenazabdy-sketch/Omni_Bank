CREATE SCHEMA IF NOT EXISTS analytics;
CREATE OR REPLACE VIEW analytics.vw_customer_activity AS
SELECT a.account_id, a.account_number,
    COALESCE(m.tx_count, 0) AS tx_count,
    COALESCE(m.gross_volume, 0) AS gross_volume
FROM core.accounts AS a
LEFT JOIN (SELECT account_id,
        COUNT(*) AS tx_count,
        SUM(amount) AS gross_volume
    FROM core.transactions
    GROUP BY account_id
) AS m
    ON a.account_id = m.account_id;

-- Crear vista materializada por cuenta y mes
DROP MATERIALIZED VIEW IF EXISTS analytics.mv_monthly_account_volume;
CREATE MATERIALIZED VIEW analytics.mv_monthly_account_volume AS
SELECT account_id,
    DATE_TRUNC('month', tx_timestamp)::DATE AS month,
    COUNT(*) AS tx_count,
    SUM(amount) AS gross_volume
FROM core.transactions
GROUP BY account_id,    DATE_TRUNC('month', tx_timestamp)::DATE
WITH DATA;

CREATE UNIQUE INDEX ux_monthly_account_volume
ON analytics.mv_monthly_account_volume (account_id, month);
-- Consultar las cinco cuentas
SELECT *
FROM analytics.vw_customer_activity
ORDER BY account_number;
-- Consultar los grupos por cuenta y mes
SELECT *
FROM analytics.mv_monthly_account_volume
ORDER BY account_id, month;
-- Resumen mensual con total
SELECT
    CASE WHEN GROUPING(month) = 1 THEN 'Total' ELSE TO_CHAR(month, 'TMMonth') END AS mes,
    COUNT(*) AS grupos,
    COALESCE(SUM(tx_count), 0) AS movimientos,
    COALESCE(SUM(gross_volume), 0) AS volumen
FROM analytics.mv_monthly_account_volume
GROUP BY GROUPING SETS ((month), ())
ORDER BY GROUPING(month), month;

REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;

/* Descripción: Si se agregara otro evento después de crear ambas vistas, aunque la actividad no inserta uno, pasaría que la vista normal mostraría el nuevo movimiento inmediatamente, mientras que la vista materializada seguiría mostrando la información anterior hasta que se actualice. */
