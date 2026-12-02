--Acumulados ROWS y RANGE por cuenta:
SELECT account_id,transaction_id, tx_timestamp,amount,
    SUM(amount) OVER (PARTITION BY account_id
        ORDER BY tx_timestamp, transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS acumulado_rows,
    SUM(amount) OVER (PARTITION BY account_id
        ORDER BY tx_timestamp
        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS acumulado_range
FROM core.transactions
ORDER BY account_id, tx_timestamp, transaction_id;
--Verificar los seis movimientos reales:
SELECT COUNT(*) AS eventos_totales
FROM core.transactions;
-- Prueba diagnóstica con dos fechas iguales:
WITH sales (id, date, amount) AS (
    VALUES
        (1, DATE '2026-09-01', 10::numeric),
        (2, DATE '2026-09-01', 20::numeric),
        (3, DATE '2026-09-02', 30::numeric)
)
SELECT id, date, amount
    SUM(amount) OVER (
        ORDER BY date, id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS acumulado_rows,
    SUM(amount) OVER (
        ORDER BY date
        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS acumulado_range
FROM sales
ORDER BY id;

/*Explicación: El reporte del proyecto es el que usa los seis movimientos reales de OmniBank.
La prueba diagnóstica es la que usa tres datos de ejemplo para ver cómo cambian los resultados de ROWS y RANGE cuando dos filas tienen la misma fecha. */

