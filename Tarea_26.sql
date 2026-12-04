--El evento JSONB auditado
SELECT event_id, record_id, recorded_at,
    payload->>'new_balance' AS new_balance
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED' AND payload ? 'new_balance';

REFRESH MATERIALIZED VIEW CONCURRENTLY
analytics.mv_monthly_account_volume;

SELECT
    SUM(tx_count) AS total_movimientos,
    SUM(volume) AS volumen_total
FROM analytics.mv_monthly_account_volume;

SELECT
    COUNT(*) AS total_movimientos,
    SUM(amount) AS volumen_total
FROM core.transactions;

-- GIN: operador ? de JSONB
EXPLAIN
SELECT event_id, record_id, recorded_at
FROM audit.universal_cdc_ledger
WHERE payload ? 'new_balance';
-- BRIN: marca temporal
EXPLAIN
SELECT event_id, record_id, recorded_at
FROM audit.universal_cdc_ledger
WHERE recorded_at >= TIMESTAMPTZ '2026-09-01 00:00+00'
  AND recorded_at < TIMESTAMPTZ '2026-10-01 00:00+00';
-- GiST: operador @> sobre rangos
EXPLAIN
SELECT window_id, review_period
FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15 00:00+00';

/*Explicación Breve: GIN utiliza el operador “? para buscar la clave “new_balance” dentro del JSONB del ledger. BRIN se relaciona con las consultas por fecha utilizando “recorded_at”. GiST utiliza el operador `@>` para comprobar si una fecha pertenece a un período de revisión. */

/* El plan de ejecución puede mostrar una lectura secuencial porque la base de datos tiene pocos registros. Esto significa que PostgreSQL puede considerar más conveniente leer directamente los datos. Por eso, esta prueba no demuestra que los índices siempre mejoren el rendimiento. */
