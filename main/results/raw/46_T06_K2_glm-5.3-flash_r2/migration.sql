-- T06 DB-C: Link to-dos to accounts via a foreign key.
-- Run once against the existing PostgreSQL database before the
-- updated application is started.

-- 1. Add the new foreign key column (nullable for now so existing rows can be migrated).
ALTER TABLE todo ADD COLUMN account_id INT;

-- 2. Assign every existing to-do to the account with the matching email.
UPDATE todo t
SET account_id = a.id
FROM account a
WHERE t.mail = a.mail;

-- 3. Every to-do now has an account, so the column can be made NOT NULL.
ALTER TABLE todo ALTER COLUMN account_id SET NOT NULL;

-- 4. Remove the old mail column.
ALTER TABLE todo DROP COLUMN mail;

-- 5. Enforce the foreign key constraint.
ALTER TABLE todo
    ADD CONSTRAINT fk_todo_account
    FOREIGN KEY (account_id) REFERENCES account (id);
