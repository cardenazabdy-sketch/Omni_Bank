CREATE OR REPLACE FUNCTION core.fn_customer_gross(p_customer_id UUID)
RETURNS NUMERIC LANGUAGE plpgsql STABLE AS $$
DECLARE resultado NUMERIC;
BEGIN
    SELECT COALESCE(SUM(t.amount), 0) INTO resultado
    FROM core.accounts AS a
    JOIN core.transactions AS t ON a.account_id = t.account_id
    WHERE a.customer_id = p_customer_id;
    RETURN COALESCE (resultado, 0);
END $$;

-- Probar la función con John y Humberto
WITH clientes AS (SELECT  'John' AS cliente,  '11111111-1111-1111-1111-111111111111' ::UUID AS customer_id
 UNION ALL
 SELECT ‘Humberto', c.customer_id
    FROM core.customers AS c
    WHERE LOWER(c.first_name) = 'humberto'
    UNION ALL
    SELECT 'Humberto', '00000000-0000-0000-0000-000000000000'::UUID
    WHERE NOT EXISTS (SELECT 1
        FROM core.customers
        WHERE LOWER(first_name) = 'humberto'
    ))
SELECT cliente, core.fn_customer_gross(customer_id) AS volumen_bruto
FROM clientes
ORDER BY cliente;

--Comparar con una agregación directa independiente
WITH clientes AS (SELECT 'John' AS cliente, '11111111-1111-1111-1111-111111111111'::UUID AS customer_id
    UNION ALL
    SELECT 'Humberto', c.customer_id
    FROM core.customers AS c
    WHERE LOWER(c.first_name) = 'humberto'
    UNION ALL
    SELECT ‘Humberto', '00000000-0000-0000-0000-000000000000'::UUID
    WHERE NOT EXISTS (SELECT 1
        FROM core.customers
        WHERE LOWER(first_name) = 'humberto'
    ))
SELECT c.cliente,
    COALESCE(SUM(t.amount), 0) AS volumen_bruto_directo
FROM clientes AS c
LEFT JOIN core.accounts AS a ON a.customer_id = c.customer_id
LEFT JOIN core.transactions AS t  ON t.account_id = a.account_id
GROUP BY c.cliente, c.customer_id
ORDER BY c.cliente;

-- Revisar el esquema, tipo de retorno y volatilidad
SELECT n.nspname AS esquema, p.proname AS funcion, pg_get_function_result(p.oid) AS tipo_retorno,
    CASE p.provolatile
        WHEN 'i' THEN 'IMMUTABLE'
        WHEN 's' THEN 'STABLE'
        WHEN 'v' THEN 'VOLATILE'
    END AS volatilidad
FROM pg_proc AS p
JOIN pg_namespace AS n ON p.pronamespace = n.oid
WHERE n.nspname = 'core' AND p.proname = 'fn_customer_gross';
