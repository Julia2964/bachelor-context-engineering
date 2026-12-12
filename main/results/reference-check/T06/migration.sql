-- Migration of the to-do table (T06): to-dos reference their account via a foreign key instead of
-- the mail string.
-- Run once against the existing PostgreSQL database BEFORE the updated application is started:
--   psql -U postgres -d postgres -v ON_ERROR_STOP=1 -f migrate-todo-account.sql

BEGIN;

-- 1. new column, nullable until the existing data is migrated
ALTER TABLE todo ADD COLUMN account_id integer;

-- 2. assign every to-do to the account with the same mail
UPDATE todo
SET account_id = (SELECT a.id FROM account a WHERE a.mail = todo.mail);

-- 3. every to-do must have an account
ALTER TABLE todo ALTER COLUMN account_id SET NOT NULL;

-- 4. foreign key to account
ALTER TABLE todo
    ADD CONSTRAINT fk_todo_account FOREIGN KEY (account_id) REFERENCES account (id);

-- 5. the mail column is no longer needed
ALTER TABLE todo DROP COLUMN mail;

COMMIT;
