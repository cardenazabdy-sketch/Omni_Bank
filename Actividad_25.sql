SELECT account_id, tx_timestamp, event_id, event_type, amount
FROM events
WHERE account_id = 'ACCT-1001' AND tx_timestamp >='2026-09-01';

SELECT account_id, customer_id, is_active
FROM accounts
WHERE customer_id = 'John' AND is_active =true;

EXPLAIN (ANALYZE, BUFFERS)
SELECT account_id,tx_timestamp,event_id, event_type, amount
FROM events
WHERE account_id = 'ACCT-1001' AND tx_timestamp >='2026-09-01';
ORDER BY tx_timestamp DESC, event_id;

EXPLAIN (ANALYZE,BUFFERS)
SELECT account_id, customer_id, is_active
FROM accounts
WHERE customer_id = 'John' AND is_active =true;
ORDER BY account_id;

CREATE INDEX IF NOT EXISTS idx_events_account_tx_timestamp
ON events (account_id, tx_timestamp DESC) INCLUDE (amount);
ANALYZE events;

CREATE INDEX IF NOT EXISTS idx_accounts_customer_active
ON accounts (customer_id, account_id) INCLUDE (account_number)
WHERE is_active = true;
ANALYZE accounts;
