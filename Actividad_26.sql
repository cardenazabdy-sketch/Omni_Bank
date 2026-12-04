-- Confirmar las columnas del ledger
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'audit' AND table_name = 'universal_cdc_ledger'
  AND column_name IN ('event_type', 'payload', 'recorded_at');
-- Inspeccionar el evento de balance
SELECT event_type, payload, recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED';

-- Crear índices GIN, BRIN y GiST
-- GIN para JSONB
CREATE INDEX IF NOT EXISTS idx_ledger_payload_gin
ON audit.universal_cdc_ledger
USING gin(payload);
-- BRIN para fechas
CREATE INDEX IF NOT EXISTS idx_ledger_recorded_at_brin
ON audit.universal_cdc_ledger
USING brin(recorded_at);
-- GIN para búsqueda textual
CREATE INDEX IF NOT EXISTS idx_transactions_description_fts
ON core.transactions
USING gin(to_tsvector('spanish', COALESCE(description, '')));

CREATE TABLE IF NOT EXISTS audit.review_windows (
    window_id bigserial PRIMARY KEY,
    review_period tstzrange NOT NULL
);
-- Insertar período de septiembre
INSERT INTO audit.review_windows(review_period)
SELECT tstzrange( '2026-09-01 00:00+00',  '2026-10-01 00:00+00', '[)')
WHERE NOT EXISTS ( SELECT 1 FROM audit.review_windows);

-- GiST para períodos
CREATE INDEX IF NOT EXISTS idx_review_windows_gist
ON audit.review_windows
USING gist(review_period);

-- Ejecutar las cuatro búsquedas
-- Búsqueda JSONB
SELECT event_type, payload, recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED' AND payload ? 'new_balance';
-- Búsqueda temporal
SELECT event_type, recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED'
ORDER BY recorded_at;
-- Búsqueda textual en español
SELECT transaction_id, description
FROM core.transactions
WHERE to_tsvector('spanish', COALESCE(description, ''))  @@ plainto_tsquery('spanish', 'balance');
-- Pertenencia al período de septiembre
SELECT window_id, review_period
FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15 00:00+00';
-- Comprobar que octubre queda fuera
SELECT window_id, review_period
FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-10-01 00:00+00';

-- Registrar los planes de ejecucion
EXPLAIN
SELECT event_type, payload
FROM audit.universal_cdc_ledger
WHERE payload ? 'new_balance';

EXPLAIN
SELECT event_type, recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED'
ORDER BY recorded_at;

EXPLAIN
SELECT transaction_id, description
FROM core.transactions
WHERE to_tsvector('spanish', COALESCE(description, '')) @@ plainto_tsquery('spanish', 'balance');

EXPLAIN
SELECT window_id
FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15 00:00+00';

REFRESH MATERIALIZED VIEW nombre_de_la_vista;

SELECT COUNT(*) AS total_movimientos
FROM core.transactions;
