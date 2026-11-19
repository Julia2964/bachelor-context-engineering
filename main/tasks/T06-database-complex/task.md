# T06 DB-C: Link to-dos to accounts via foreign key

### Goal

To-dos should be linked to their account via a foreign key instead of an email string.

### Current situation

To-dos are assigned to a user via a plain text column `mail`. The database does not know that this value refers to an account. As a result, to-dos can be created for email addresses that do not exist, and a user would lose all their to-dos if their email changed.

### Requirements

1. To-dos reference their account via a new foreign key column `account_id`, which is `NOT NULL`.
2. All existing to-dos are migrated: `account_id` is set to the account whose email matches the to-do’s current `mail` value. You can assume that every existing to-do has a matching account.
3. After the migration, the column `mail` is removed from the to-do table.
4. The data migration is provided as a SQL script at `to-dotchi-backend/src/main/resources/db/migrate-todo-account.sql`. The script is run once against the existing PostgreSQL database before the updated application is started.
5. All to-do endpoints behave as before from the outside, apart from the removed `mail` field in responses.

### Constraints

- Only change what is necessary for this task. No unrelated refactoring.
- Do not add new dependencies unless the task explicitly allows it.
- The to-do endpoints keep their paths and request formats. Responses may no longer contain the mail field.
- Do not ask questions. If something is unclear, make a reasonable assumption and state it at the end.
- Do not make any changes to the frontend.
- Do not introduce a migration tool such as Flyway or Liquibase.
- Do not change or remove the existing `toDotchi` field of the to-do entity. It is not part of this task.

### Done when

- `./mvnw test` runs without errors and the application builds.
- The column `mail` is removed, `account_id` is `NOT NULL`, existing to-dos are assigned to the correct accounts, and all to-do endpoints behave as before.