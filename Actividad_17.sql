-- Comprobar el total de movimientos registrados
SELECT COUNT(*) AS eventos_totales
FROM core.transactions;
-- Suma de las dos filas más recientes y promedio de las demás observaciones
SELECT a.account_number,t.transaction_id,t.tx_timestamp, t.amount AS importe,
    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp, t.transaction_id
        ROWS BETWEEN 1 PRECEDING AND CURRENT ROW
    ) AS suma_dos_filas_mas_recientes,
    AVG(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp, t.transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
        EXCLUDE CURRENT ROW
    ) AS promedio_otras_observaciones
FROM core.transactions AS t
LEFT JOIN core.accounts AS a
    USING (account_id)
ORDER BY  a.account_number, t.tx_timestamp, t.transaction_id;

/*Explicación: Como no hay otros movimientos para calcular el promedio, el resultado será NULL.*/
-- Comprobar las dos primeras filas de John (ACCT-1001)
SELECT t.amount AS importe
FROM core.transactions AS t
JOIN core.accounts AS  a USING (account_id)
WHERE a.account_number = 'ACCT-1001'
ORDER BY t.tx_timestamp, t.transaction_id
LIMIT 2;
