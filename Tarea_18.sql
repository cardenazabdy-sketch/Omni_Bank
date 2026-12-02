SELECT GROUPING (currency,account_type) AS subtotal_level, currency, account_type, 
COUNT(*) AS account_count, SUM(balance) AS total_balance
FROM core.accounts WHERE is_active = true
GROUP BY CUBE (currency,account_type)
ORDER BY subtotal_level, currency, account_type;
SELECT SUM(balance) AS total_general
FROM core.accounts WHERE is_active = true;
/* Explicación: Al sumar todas las filas del CUBE volverá a contar los mismos saldos varias veces, porque aparecen en los grupos, subtotales y también en el total general. */
