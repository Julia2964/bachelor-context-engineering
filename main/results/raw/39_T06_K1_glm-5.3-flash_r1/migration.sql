-- T06 DB-C: Link to-dos to accounts via foreign key.
-- Run once against the existing PostgreSQL database before starting the updated application.

-- 1. Add the new foreign key column (nullable for now so existing rows can be backfilled).
ALTER TABLE todo ADD COLUMN account_id INTEGER;

-- 2. Migrate existing to-dos: match the old mail value to the account's mail.
UPDATE todo t
SET account_id = a.id
FROM account a
WHERE t.mail = a.mail;

-- 3. Enforce NOT NULL now that every row has an account.
ALTER TABLE todo ALTER COLUMN account_id SET NOT NULL;

-- 4. Add the foreign key constraint.
ALTER TABLE todo
    ADD CONSTRAINT fk_todo_account
    FOREIGN KEY (account_id)
    REFERENCES account (id);

-- 5. Drop the old mail column.
ALTER TABLE todo DROP COLUMN mail;
