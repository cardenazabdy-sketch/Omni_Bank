GRANT UPDATE (balance) ON core.accounts TO omnibank_app;
DROP POLICY IF EXISTS accounts_update_by_customer ON core.accounts;

CREATE POLICY accounts_update_by_customer ON core.accounts
FOR UPDATE TO omnibank_app
USING ( customer_id = NULLIF(current_setting('omnibank.customer_id', true), '')::uuid )
WITH CHECK ( customer_id = NULLIF(current_setting('omnibank.customer_id', true), '')::uuid );

BEGIN;
SET LOCAL ROLE omnibank_app;
SELECT set_config( 'omnibank.customer_id','11111111-1111-1111-1111-111111111111', true );

-- Consultar las dos cuentas de John
SELECT account_number, balance
FROM core.accounts
ORDER BY account_number;
-- Actualizar la cuenta de John
WITH actualizacion AS (UPDATE core.accounts SET balance = balance + 1.00
    WHERE account_number = 'ACCT-1001'
    RETURNING account_number, balance)
SELECT COUNT(*) AS filas_actualizadas
FROM actualizacion;

-- Comprobar el balance actualizado
SELECT account_number, balance
FROM core.accounts
WHERE account_number = 'ACCT-1001';
-- Intentar actualizar la cuenta de Jane
WITH actualizacion AS (UPDATE core.accounts SET balance = balance + 1.00
    WHERE account_number = 'ACCT-2001'
    RETURNING account_number
)
SELECT COUNT(*) AS filas_actualizadas_jane
FROM actualizacion;
-- Comprobar que la cuenta de Jane no es visible
SELECT account_number
FROM core.accounts
WHERE account_number = 'ACCT-2001';
ROLLBACK;
-- Comprobar el balance restaurado como administrador
SELECT account_number, balance
FROM core.accounts
WHERE account_number = 'ACCT-1001';
-- Comprobar cero filas sin contexto
BEGIN;
SET LOCAL ROLE omnibank_app;
SELECT COUNT(*) AS filas_sin_contexto
FROM core.accounts;
ROLLBACK;

