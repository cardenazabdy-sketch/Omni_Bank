SELECT account_id, tx_type, tx_id, amount
FROM transactions
WHERE customer_name = 'John' AND tx_type = 'WITHDRAWAL'
AND amount >=50
ORDER BY tx_id;
EXPLAIN (ANALYZE, BUFFERS)
SELECT account_id,tx_type, tx_id, amount
FROM transactions
WHERE customer_name = 'John' AND tx_type = 'WITHDRAWAL'
AND amount >=50
ORDER BY tx_id;

SELECT account_id, customer_id, account_number, is_active
FROM accounts
WHERE customer_id = (SELECT customer_id
FROM accounts WHERE account_number = 'ACCT-1001')
AND account_number = 'ACCT-1001' AND is_active = true;
CREATE INDEX IF NOT EXISTS idx_accounts_active_customer
ON accounts(customer_id, account_number)
WHERE is_active = true;
ANALYZE accounts;

EXPLAIN (ANALYZE,BUFFERS)
SELECT account_id, customer_id, account_number, is_active
FROM accounts
WHERE account_number = 'ACCT-1001'
AND is_active = true;
