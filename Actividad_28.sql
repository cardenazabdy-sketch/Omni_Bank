--Muestra aislada de deduplicacion de entregas
WITH entregas AS ( SELECT *
    FROM (VALUES (1, 'E-1', TIMESTAMPTZ '2026-09-01 10:01+00'),
                 (2, 'E-1', TIMESTAMPTZ '2026-09-01 10:02+00'),
                 (3, 'E-2', TIMESTAMPTZ '2026-09-01 11:01+00')
    ) AS v(delivery_id, event_key, received_at) ), ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY event_key
               ORDER BY received_at DESC, delivery_id DESC
           ) AS rn
    FROM entregas
)
SELECT delivery_id, event_key, received_at, rn
FROM ranked 
WHERE rn = 1
ORDER BY event_key;

-- Vista de flujo registrado por evento
CREATE OR REPLACE VIEW analytics.vw_account_recorded_flow AS
SELECT t.transaction_id,t.account_id,t.tx_type,t.amount,t.tx_timestamp, t.amount AS gross_volume, core.fn_signed_amount(t.tx_type, t.amount) AS net_recorded_flow,

    SUM(t.amount) OVER (PARTITION BY t.account_id
        ORDER BY t.tx_timestamp, t.transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS gross_volume_cumulative,

    COUNT(*) OVER (PARTITION BY t.account_id
        ORDER BY t.tx_timestamp
        RANGE BETWEEN INTERVAL '72 hours' PRECEDING AND CURRENT ROW) AS events_72h
FROM core.transactions t;

-- Consultar los eventos y sus metricas
SELECT transaction_id, account_id,tx_type,amount, tx_timestamp, gross_volume,net_recorded_flow,gross_volume_cumulative, events_72h
FROM analytics.vw_account_recorded_flow
ORDER BY account_id, tx_timestamp, transaction_id;

-- Resumen por cliente con cuentas distintas preagregadas
WITH account_counts AS ( SELECT customer_id,
        COUNT(DISTINCT account_id) AS distinct_accounts
    FROM core.accounts
    GROUP BY customer_id
),
customer_flows AS (
    SELECT a.customer_id,
        COUNT(v.transaction_id) AS total_events,
        COALESCE(SUM(v.gross_volume), 0) AS gross_volume,
        COALESCE(SUM(v.net_recorded_flow), 0) AS net_recorded_flow
    FROM core.accounts a
    LEFT JOIN analytics.vw_account_recorded_flow v ON v.account_id = a.account_id
    GROUP BY a.customer_id
)
SELECT c.customer_id,c.first_name,c.last_name,
    COALESCE(ac.distinct_accounts, 0) AS distinct_accounts,
    COALESCE(cf.total_events, 0) AS total_events,
    COALESCE(cf.gross_volume, 0) AS gross_volume,
    COALESCE(cf.net_recorded_flow, 0) AS net_recorded_flow
FROM core.customers c
LEFT JOIN account_counts ac ON ac.customer_id = c.customer_id
LEFT JOIN customer_flows cf ON cf.customer_id = c.customer_id
ORDER BY c.first_name;

--Comparar directamente a John y Humberto
WITH account_counts AS ( SELECT customer_id,
        COUNT(DISTINCT account_id) AS distinct_accounts
    FROM core.accounts
    GROUP BY customer_id
),
customer_flows AS (SELECT a.customer_id,
        COUNT(v.transaction_id) AS total_events,
        COALESCE(SUM(v.gross_volume), 0) AS gross_volume,
        COALESCE(SUM(v.net_recorded_flow), 0) AS net_recorded_flow
    FROM core.accounts a
    LEFT JOIN analytics.vw_account_recorded_flow v ON v.account_id = a.account_id
    GROUP BY a.customer_id
)
SELECT c.first_name,
    COALESCE(ac.distinct_accounts, 0) AS distinct_accounts,
    COALESCE(cf.total_events, 0) AS total_events,
    COALESCE(cf.gross_volume, 0) AS gross_volume,
    COALESCE(cf.net_recorded_flow, 0) AS net_recorded_flow
FROM core.customers c
LEFT JOIN account_counts ac ON ac.customer_id = c.customer_id
LEFT JOIN customer_flows cf  ON cf.customer_id = c.customer_id
WHERE c.first_name IN ('John', 'Humberto')
ORDER BY c.first_name;

-- Comprobar la ventana de 72 horas de John
SELECT c.first_name,v.transaction_id,v.tx_timestamp,  v.events_72h
FROM analytics.vw_account_recorded_flow v
JOIN core.accounts a ON a.account_id = v.account_id
JOIN core.customers c ON c.customer_id = a.customer_id
WHERE c.first_name = 'John'
  AND v.tx_timestamp >= TIMESTAMPTZ '2026-09-03 00:00+00'
  AND v.tx_timestamp < TIMESTAMPTZ '2026-09-04 00:00+00'
ORDER BY v.tx_timestamp;

-- Consultar el balance almacenado por separado
SELECT account_number, balance
FROM core.accounts
WHERE account_number = 'ACCT-1001';
