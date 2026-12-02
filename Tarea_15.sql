SELECT t.transaction_id, t.account_id, a.currency, t.amount,
       AVG(t.amount) OVER (PARTITION BY t.account_id) AS promedio_cuenta,
       AVG(t.amount) OVER (PARTITION BY a.currency)   AS promedio_moneda,
       SUM(t.amount) OVER ( PARTITION BY t.account_id ORDER BY t.tx_timestamp, t.transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS volumen
FROM core.transactions AS t
JOIN core.accounts AS a ON a.account_id = t.account_id
ORDER BY t.account_id, t.tx_timestamp, t.transaction_id;
-- Verificación independiente: promedio de ACCT-1001 (debe dar 100)
SELECT account_id,
    COUNT(*) AS total_movimientos,
    AVG(amount) AS promedio_cuenta
FROM core.transactions
WHERE account_id = 'ACCT-1001'
GROUP BY account_id;
-- Verificación independiente: promedio de los eventos USD (debe dar 200)
SELECT a.currency, COUNT(*) AS total_eventos,
    AVG(t.amount) AS promedio_moneda
FROM core.transactions AS t
INNER JOIN core.accounts AS a ON t.account_id = a.account_id
WHERE a.currency = 'USD'
GROUP BY a.currency;

/*Explicación: Una ventana no reemplaza el balance almacenado porque solo ayuda a revisar los movimientos de dinero, pero el balance nos dice cuánto dinero queda en la cuenta después de algún retiro. */
