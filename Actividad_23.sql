CREATE OR REPLACE FUNCTION core.fn_signed_amount(p_type core.tipo_transaccion,p_amount numeric)
RETURNS numeric LANGUAGE sql IMMUTABLE STRICT AS $$
 SELECT CASE p_type
  WHEN 'DEPOSIT' THEN p_amount
  WHEN 'WITHDRAWAL' THEN -p_amount
  WHEN 'TRANSFER' THEN -p_amount
 END; $$;

SELECT core.fn_signed_amount('DEPOSIT', 25) AS deposito,
       core.fn_signed_amount('WITHDRAWAL', 5) AS retiro;

CREATE OR REPLACE PROCEDURE core.prc_record_deposit(p_account_id uuid,p_amount numeric)
LANGUAGE plpgsql AS $$
BEGIN
 IF p_amount IS NULL OR p_amount<=0 THEN RAISE EXCEPTION 'Importe positivo requerido'; END IF;
 UPDATE core.accounts SET balance=balance+p_amount
 WHERE account_id=p_account_id AND is_active;
 IF NOT FOUND THEN RAISE EXCEPTION 'Cuenta no encontrada'; END IF;
 INSERT INTO core.transactions(account_id, tx_type, amount)
 VALUES(p_account_id, 'DEPOSIT', p_amount);
END; $$;

-- Antes
SELECT a.balance,
       (SELECT COUNT(*) FROM core.transactions t WHERE t.account_id = a.account_id) AS eventos,
       (SELECT COUNT(*) FROM core.transactions t WHERE t.account_id = a.account_id AND t.tx_type = 'DEPOSIT') AS depositos
FROM core.accounts a WHERE a.account_number = 'ACCT-1001';

-- Prueba reversible
BEGIN;
DO $$
DECLARE v_id uuid;
BEGIN
 SELECT account_id INTO v_id FROM core.accounts WHERE account_number = 'ACCT-1001';
 CALL core.prc_record_deposit(v_id, 25);
END $$;

SELECT a.balance,
       (SELECT COUNT(*) FROM core.transactions t WHERE t.account_id = a.account_id) AS eventos,
       (SELECT COUNT(*) FROM core.transactions t WHERE t.account_id = a.account_id AND t.tx_type = 'DEPOSIT') AS depositos
FROM core.accounts a WHERE a.account_number = 'ACCT-1001';

SELECT t.tx_type, t.amount
FROM core.transactions t
JOIN core.accounts a ON a.account_id = t.account_id
WHERE a.account_number = 'ACCT-1001' AND t.tx_type = 'DEPOSIT' AND t.amount = 25;
ROLLBACK;

-- Después
SELECT a.balance,
       (SELECT COUNT(*) FROM core.transactions t WHERE t.account_id = a.account_id) AS eventos,
       (SELECT COUNT(*) FROM core.transactions t WHERE t.account_id = a.account_id AND t.tx_type = 'DEPOSIT') AS depositos
FROM core.accounts a WHERE a.account_number = 'ACCT-1001';
