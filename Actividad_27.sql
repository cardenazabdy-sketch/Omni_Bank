DO $$
BEGIN
    IF NOT EXISTS ( SELECT 1 FROM pg_roles WHERE rolname = 'omnibank_app'
    ) THEN
        CREATE ROLE omnibank_app NOLOGIN NOBYPASSRLS;
    END IF; END $$;

GRANT USAGE ON SCHEMA core TO omnibank_app;
GRANT SELECT ON core.accounts TO omnibank_app;

ALTER TABLE core.accounts ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS accounts_select_by_customer ON core.accounts;

CREATE POLICY accounts_select_by_customer ON core.accounts
FOR SELECT TO omnibank_app
USING ( customer_id = NULLIF(current_setting('omnibank.customer_id', true), '')::uuid);

BEGIN;
SET LOCAL ROLE omnibank_app;

SELECT COUNT(*) AS sin_contexto
FROM core.accounts;

-- Establecer el UUID de John
SELECT set_config( 'omnibank.customer_id', '11111111-1111-1111-1111-111111111111', true);
-- Consultar las cuentas visibles de John
SELECT account_number, customer_id
FROM core.accounts
ORDER BY account_number;
ROLLBACK;

BEGIN;
SET LOCAL ROLE omnibank_app;

SELECT COUNT(*) AS sin_contexto_nuevamente
FROM core.accounts;
ROLLBACK;

/* Explicación: USING sirve para filtrar las filas que el usuario puede ver. En este caso, compara el customer_id de cada cuenta con el customer_id establecido en el contexto de la aplicación. Así, John solamente puede ver sus propias cuentas. */

/*La futura política de actualización también necesitará WITH CHECK, porque no basta con comprobar qué filas puede modificar el usuario; también debe verificar que, después de la actualización, el “customer_id”  siga correspondiendo al cliente autorizado. De esta manera, se evita que una cuenta termine asociada a otro cliente. */
