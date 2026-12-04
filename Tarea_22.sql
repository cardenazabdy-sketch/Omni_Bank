CREATE OR REPLACE FUNCTION core.fn_account_tx_count( p_account_id UUID)
RETURNS BIGINT LANGUAGE plpgsql STABLE AS $$
DECLARE resultado BIGINT;
BEGIN
    SELECT COUNT(*) INTO resultado
    FROM core.transactions
    WHERE account_id = p_account_id;
    RETURN resultado;
END; $$;

-- Probar la función con ACCT-3002 y ACCT-1001
SELECT   a.account_number,
    core.fn_account_tx_count(a.account_id) AS eventos
FROM core.accounts AS a
WHERE a.account_number IN ('ACCT-3002', 'ACCT-1001')
ORDER BY a.account_number;

-- Comparar con un COUNT(*) directo
SELECT a.account_number,
    COUNT(t.transaction_id) AS eventos_directos
FROM core.accounts AS a
LEFT JOIN core.transactions AS t ON a.account_id = t.account_id
WHERE a.account_number IN ('ACCT-3002', 'ACCT-1001')
GROUP BY a.account_id, a.account_number
ORDER BY a.account_number;

-- Comprobar el tipo de retorno y la volatilidad
SELECT n.nspname AS esquema, p.proname AS funcion,
    pg_get_function_result(p.oid) AS tipo_retorno,
    CASE p.provolatile
        WHEN 'i' THEN 'IMMUTABLE'
        WHEN 's' THEN 'STABLE'
        WHEN 'v' THEN 'VOLATILE'
    END AS volatilidad
FROM pg_proc AS p
JOIN pg_namespace AS n ON p.pronamespace = n.oid
WHERE n.nspname = 'core' AND p.proname = 'fn_account_tx_count';

-- Probar con un UUID sin cuenta
SELECT core.fn_account_tx_count( '00000000-0000-0000-0000-000000000000') AS eventos;
