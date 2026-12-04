-- Identificar el movimiento histórico
SELECT transaction_id, amount, transaction_type, account_id
FROM core.transactions
WHERE transaction_id = '10000000-0000-0000-0000-000000000001';

CREATE OR REPLACE FUNCTION core.prevent_transaction_history_changes()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 'Historial inmutable: no se permite % sobre core.transactions. ID: %',
        TG_OP, OLD.transaction_id;
    RETURN OLD;
END; $$;

DROP TRIGGER IF EXISTS trg_prevent_transaction_history_changes
ON core.transactions;

CREATE TRIGGER trg_prevent_transaction_history_changes
BEFORE UPDATE OR DELETE ON core.transactions
FOR EACH ROW
EXECUTE FUNCTION core.prevent_transaction_history_changes();

DO $$
BEGIN
    UPDATE core.transactions SET amount = 200
    WHERE transaction_id = '10000000-0000-0000-0000-000000000001';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazo de UPDATE: %', SQLERRM;
END; $$;
-- Comprobar que la fila original permanece igual
SELECT transaction_id, amount, transaction_type, account_id
FROM core.transactions
WHERE transaction_id = '10000000-0000-0000-0000-000000000001';
-- Intentar eliminar y capturar el rechazo

DO $$
BEGIN
    DELETE FROM core.transactions
    WHERE transaction_id = '10000000-0000-0000-0000-000000000001';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazo de DELETE: %', SQLERRM;
END; $$;

-- Comprobar nuevamente la fila original
SELECT transaction_id, amount, transaction_type, account_id
FROM core.transactions
WHERE transaction_id = '10000000-0000-0000-0000-000000000001';

-- Comprobar el evento de balance 
SELECT event_id, event_type, payload, recorded_at
FROM audit.universal_cdc_ledger
WHERE source_table = 'core.accounts' AND event_type = 'BALANCE_UPDATED'
ORDER BY event_id;

