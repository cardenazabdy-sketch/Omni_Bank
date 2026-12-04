CREATE SCHEMA IF NOT EXISTS audit;

CREATE TABLE IF NOT EXISTS audit.universal_cdc_ledger (
    event_id BIGSERIAL PRIMARY KEY,
    source_table TEXT NOT NULL,
    event_type TEXT NOT NULL,
    record_id UUID NOT NULL,
    payload JSONB NOT NULL,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
-- Balance inicial de ACCT-3001
SELECT account_id, account_number, balance
FROM core.accounts
WHERE account_number = 'ACCT-3001';

-- Comprobar que todavía no exista un evento de balance
SELECT *
FROM audit.universal_cdc_ledger
WHERE source_table = 'core.accounts'
  AND event_type = 'BALANCE_UPDATED'
  AND record_id = (
      SELECT account_id
      FROM core.accounts
      WHERE account_number = 'ACCT-3001');

CREATE OR REPLACE FUNCTION audit.log_balance_change()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO audit.universal_cdc_ledger  (source_table, event_type, record_id, payload )
    VALUES (  'core.accounts', 'BALANCE_UPDATED',  NEW.account_id,jsonb_build_object( 'old_balance', OLD.balance, 'new_balance', NEW.balance ) );
    RETURN NEW;
END; $$;

CREATE TRIGGER trg_audit_balance_change
AFTER UPDATE OF balance ON core.accounts
FOR EACH ROW
WHEN (OLD.balance IS DISTINCT FROM NEW.balance)
EXECUTE FUNCTION audit.log_balance_change();

-- Actualizar el balance de ACCT-3001 una sola vez
UPDATE core.accounts SET balance = 1
WHERE account_number = 'ACCT-3001' AND balance = 0;

-- Comprobar el balance actualizado
SELECT account_number, balance
FROM core.accounts
WHERE account_number = 'ACCT-3001';

-- Consultar el evento registrado en el ledger
SELECT event_id,source_table,event_typerecord_id, payload,
    payload ->> 'old_balance' AS old_balance,
    payload ->> 'new_balance' AS new_balance, recorded_at
FROM audit.universal_cdc_ledger
WHERE source_table = 'core.accounts' AND event_type = 'BALANCE_UPDATED'
  AND record_id = (
      SELECT account_id
      FROM core.accounts
      WHERE account_number = 'ACCT-3001') 
      ORDER BY event_id;

-- Comprobar que asignar el mismo balance no genere otro evento
UPDATE core.accounts SET balance = 1
WHERE account_number = 'ACCT-3001' AND balance = 1;

-- Verificar que solamente exista un evento
SELECT
    COUNT(*) AS eventos_balance
FROM audit.universal_cdc_ledger
WHERE source_table = 'core.accounts'
  AND event_type = 'BALANCE_UPDATED'
  AND record_id = (
      SELECT account_id
      FROM core.accounts
      WHERE account_number = 'ACCT-3001');

-- Comprobar el estado final de la cuenta
SELECT account_number, balance
FROM core.accounts
WHERE account_number = 'ACCT-3001';
