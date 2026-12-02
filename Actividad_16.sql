INSERT INTO core.transactions (transaction_id, account_id, tx_type, amount, tx_timestamp, description)
VALUES ('10000000-0000-0000-0000-000000000005',
              'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
              'WITHDRAWAL', 75, '2026-10-01 10:00+00', 'Retiro histórico de octubre'),
             ('10000000-0000-0000-0000-000000000006',
              'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
              'DEPOSIT', 125, '2026-10-02 10:00+00', 'Depósito histórico de octubre')
ON CONFLICT (transaction_id) DO NOTHING;

WITH totales AS (
    SELECT a.account_id, a.account_number, a.currency,
           COALESCE(SUM(t.amount), 0) AS total
    FROM core.accounts a
    LEFT JOIN core.transactions t USING (account_id)
    WHERE a.status = 'ACTIVE'
    GROUP BY a.account_id, a.account_number, a.currency
)
SELECT account_number, currency, total,
       DENSE_RANK() OVER (ORDER BY total DESC)  AS rango,
       NTILE(4)  OVER (ORDER BY total DESC, account_id) AS cuartil
FROM totales
ORDER BY rango, account_number;
-- Control de eventos totales y volumen
SELECT COUNT(*) AS eventos, SUM(amount) AS volumen
FROM core.transactions;
-- LAG y LEAD (eventos reales dentro de cada cuenta, con desempate)
SELECT a.account_number, t.transaction_id, t.tx_timestamp, t.amount,
       LAG(t.amount)  OVER w AS monto_anterior,
       LEAD(t.amount) OVER w AS monto_siguiente
FROM core.transactions AS t LEFT JOIN core.accounts  AS a USING (account_id)
ORDER BY a.account_number, t.tx_timestamp, t.transaction_id;
