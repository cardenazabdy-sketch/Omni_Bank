SELECT transaction_id, amount, account_id,
    AVG(amount) OVER ( PARTITION BY account_id) AS promedio_cuenta,
    SUM(amount) OVER (
        PARTITION BY account_id ORDER BY tx_timestamp, transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS volumen_bruto_acumulado
FROM core.transactions 
ORDER BY account_id, tx_timestamp, transaction_id;

SELECT COUNT(*) AS total_movimientos
FROM core.transactions
WHERE account_id = 'ACCT-1001';

SELECT COUNT(*) AS total_eventos
FROM core.transactions;
