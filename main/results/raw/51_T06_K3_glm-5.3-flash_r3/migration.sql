-- T06 DB-C: Link to-dos to accounts via foreign key
-- Run once against the existing PostgreSQL database
-- BEFORE starting the updated application.

-- 1. Add the new foreign key column (nullable for now so existing rows can be migrated)
ALTER TABLE todo ADD COLUMN account_id INTEGER;

-- 2. Assign every existing to-do to the account with the matching mail
UPDATE todo t
SET account_id = a.id
FROM account a
WHERE t.mail = a.mail;

-- 3. Make the new column mandatory (every existing to-do is assumed to have a matching account)
ALTER TABLE todo ALTER COLUMN account_id SET NOT NULL;

-- 4. Add the foreign key constraint to the account table
ALTER TABLE todo
    ADD CONSTRAINT fk_todo_account FOREIGN KEY (account_id) REFERENCES account (id);

-- 5. Remove the old mail column
ALTER TABLE todo DROP COLUMN mail;
