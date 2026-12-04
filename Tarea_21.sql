--Comprobar que la vista materializada está poblada
SELECT schemaname, matviewname, ispopulated
FROM pg_matviews
WHERE schemaname = 'analytics' AND matviewname = 'mv_monthly_account_volume';

--Comprobar el índice único
SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'analytics'  AND tablename = 'mv_monthly_account_volume';

REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;

--Agrupar los resultados de la vista materializada por mes
SELECT month,
    COUNT(*) AS grupos,
    SUM(tx_count) AS eventos,
    SUM(gross_volume) AS volumen
FROM analytics.mv_monthly_account_volume
GROUP BY month
ORDER BY month;

--Comparar directamente con core.transactions
SELECT
    DATE_TRUNC('month', tx_timestamp)::DATE AS month,
    COUNT(DISTINCT account_id) AS grupos,
    COUNT(*) AS eventos,
    SUM(amount) AS volumen
FROM core.transactions
GROUP BY DATE_TRUNC('month', tx_timestamp)
ORDER BY month;

--Comprobar que la vista normal conserva las cinco cuentas
SELECT *
FROM analytics.vw_customer_activity
ORDER BY account_number;

/* Explicación: La vista normal muestra la información actual de las tablas cada vez que se consulta. En cambio, la vista materializada guarda los resultados anteriores, por eso, si en el futuro se agregaran nuevos eventos, necesitaría otro refresco para mostrar esos cambios. En esta prueba no se agregan datos, así que los totales siguen siendo los mismos. */

/* Indicación: La clave única está formada por las columnas account_id y month, porque identifican cada cuenta y el mes al que pertenecen sus eventos. Si el índice fuera solo sobre account_id, no permitiría distinguir septiembre de octubre para John y Jane, ya que sus cuentas tienen eventos en ambos meses. */
