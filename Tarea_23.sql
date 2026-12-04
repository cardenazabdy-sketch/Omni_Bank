-- Procedimiento de retiro
CREATE OR REPLACE PROCEDURE core.prc_record_withdrawal(p_account_id uuid, p_amount numeric)
LANGUAGE plpgsql AS $$
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Importe positivo requerido';
    END IF;

    UPDATE core.accounts SET balance = balance - p_amount
    WHERE account_id = p_account_id AND balance >= p_amount;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Fondos insuficientes';
    END IF;

    INSERT INTO core.transactions(account_id, tx_type, amount)
    VALUES (p_account_id, 'WITHDRAWAL', p_amount);
END; $$;

-- Antes de la prueba (balance 4950; anota los movimientos)
SELECT a.balance,
       COUNT(t.transaction_id) AS movimientos
FROM core.accounts a
LEFT JOIN core.transactions t ON t.account_id = a.account_id
WHERE a.account_number = 'ACCT-1001'
GROUP BY a.account_id, a.balance;

-- Retiro mayor al saldo (error esperado: Fondos insuficientes)
DO $$
DECLARE v_id uuid;
BEGIN
    SELECT account_id INTO v_id
    FROM core.accounts
    WHERE account_number = 'ACCT-1001';

BEGIN
    CALL core.prc_record_withdrawal(v_id, 10000);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Retiro rechazado por fondos insuficientes';
END;
END; $$;

-- Después del rechazo (iguales al paso 2, sin evento nuevo)
SELECT a.balance,
       COUNT(t.transaction_id) AS movimientos
FROM core.accounts a
LEFT JOIN core.transactions t ON t.account_id = a.account_id
WHERE a.account_number = 'ACCT-1001'
GROUP BY a.account_id, a.balance;


-- Retiro válido en transacción reversible
BEGIN;

DO $$
DECLARE v_id uuid;
BEGIN
    SELECT account_id INTO v_id
    FROM core.accounts
    WHERE account_number = 'ACCT-1001';

    CALL core.prc_record_withdrawal(v_id, 50);
END; $$;

-- Dentro de la transacción (balance 4900 y un movimiento más)
SELECT a.balance,
       COUNT(t.transaction_id) AS movimientos
FROM core.accounts a
LEFT JOIN core.transactions t ON t.account_id = a.account_id
WHERE a.account_number = 'ACCT-1001'
GROUP BY a.account_id, a.balance;

-- Movimiento registrado (WITHDRAWAL, 50)
SELECT tx_type, amount
FROM core.transactions
WHERE account_id = (SELECT account_id FROM core.accounts WHERE account_number = 'ACCT-1001')
  AND tx_type = 'WITHDRAWAL'
  AND amount = 50;
ROLLBACK;

-- Después del ROLLBACK (balance 4950 y los movimientos del paso 2)
SELECT a.balance,
       COUNT(t.transaction_id) AS movimientos
FROM core.accounts a
LEFT JOIN core.transactions t ON t.account_id = a.account_id
WHERE a.account_number = 'ACCT-1001'
GROUP BY a.account_id, a.balance;
