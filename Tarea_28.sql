CREATE MATERIALIZED VIEW IF NOT EXISTS analytics.mv_customer_flow AS
WITH cuentas AS ( SELECT customer_id,
        COUNT(DISTINCT account_id) AS account_count
    FROM core.accounts
    GROUP BY customer_id), movimientos AS ( SELECT ac.customer_id,
        COALESCE(SUM(tr.amount), 0) AS gross_volume,
        COALESCE( SUM(core.fn_signed_amount(tr.tx_type, tr.amount)), 0
        ) AS net_recorded_flow
    FROM core.accounts ac
    LEFT JOIN core.transactions tr ON ac.account_id = tr.account_id
    GROUP BY ac.customer_id )
SELECT c.customer_id, c.email,
    COALESCE(cu.account_count, 0) AS account_count,
    COALESCE(m.gross_volume, 0) AS gross_volume,
    COALESCE(m.net_recorded_flow, 0) AS net_recorded_flow
FROM core.customers c
LEFT JOIN cuentas cu ON c.customer_id = cu.customer_id
LEFT JOIN movimientos m ON c.customer_id = m.customer_id
WITH DATA;

CREATE UNIQUE INDEX IF NOT EXISTS uq_customer_flow_id
ON analytics.mv_customer_flow (customer_id);

SELECT customer_id,email,account_count,gross_volume,net_recorded_flow
FROM analytics.mv_customer_flow
ORDER BY customer_id;

SELECT
    (SELECT COUNT(*) FROM core.customers) AS total_customers,
    (SELECT COUNT(*) FROM core.accounts) AS total_accounts,
    (SELECT COUNT(*) FROM core.transactions) AS total_movements,
    (SELECT SUM(amount) FROM core.transactions) AS source_gross_volume;

/*Explicación: El modelo considera TRANSFER como una salida de dinero de la cuenta asociada, pero no identifica la cuenta que recibe el dinero. Se requiere REFRESH MATERIALIZED VIEW cuando cambian los datos originales para que el resumen tenga la información reciente. El balance inicial no se recupera de la suma parcial porque no contamos con todos los movimientos históricos de la cuenta, por eso se consulta por separado. */
