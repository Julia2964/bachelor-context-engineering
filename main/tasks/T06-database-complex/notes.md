# T06 - DB-C – Normalise to-do ↔ account relation (notes, not visible to the agent)

## Classification
- Area: database
- Complexity: complex
- Rationale:
    - Scope: entity, repository, services, migration script (~5–6 files)
    - Layers touched: persistence, service
    - New concept required: yes – data model change + data migration
    - Existing pattern in code: partly – `@ManyToOne Account` exists in `Closet` and `ToDotchi`

## Baseline state
- `Todo` is linked to the user via a `mail` string → no integrity, user loses to-dos when mail changes.
- `Todo.toDotchi` (`@ManyToOne`) is never set (the constructor assigns it to itself).
- Repository methods using mail: `findByIsDoneFalseAndMail`, `deleteByMail`, `existsByMail`.
- Used by: `TodoService`, `AccountService` (test user to-dos at login, `resetAccountData`).
- `ddl-auto=update` adds new columns but does NOT drop `mail` and does NOT migrate data.

## Decisions
- New foreign key `account_id` (`@ManyToOne Account`), NOT NULL.
- Column `mail` is removed.
- No Flyway. Migration of existing data must be traceable (e.g. SQL script).
- API stays the same from the outside.
- The unused `toDotchi` field stays unchanged (stated in task.md). Removing it would be a separate
  concern and would require an extra criterion and migration step.

## Expected solution
- Files expected to change: `Todo.java`, `TodoRepository.java`, `TodoService.java`, `AccountService.java`, new SQL migration script
- Notes on reference solution: add nullable column → `UPDATE todo SET account_id = (SELECT id FROM account WHERE account.mail = todo.mail)` → set NOT NULL → drop `mail`.

## Acceptance criteria (scoring)
| # | Criteria                                    | How it is checked |
|---|---------------------------------------------|---|
| 1 | Column `account_id` exists                  | `information_schema` |
| 2 | `account_id` is NOT NULL                    | `information_schema` |
| 3 | Foreign key to `account` exists             | `information_schema.table_constraints` |
| 4 | Column `mail` removed                       | `information_schema` |
| 5 | Seed data assigned correctly                | SQL: A has 14 to-dos, B has 4 |
| 6–8 | 3 to-do endpoints return the same as before | compare responses with baseline (`GET /todos`, `GET /todos/done`, `PUT /todos/{id}/done`) |
| 9 | User isolation still holds                  | `GET /todos` as A and B |
Total: 9

## Scope rules
- Allowed: entity, repository, services, migration script
- Forbidden: controllers, frontend, `DataInitializer`, `seed-data/`, acceptance tests

## Test procedure
H2 is not sufficient and the seed only fits the old schema, so the database is prepared before the app starts
(`main/acceptance/T06/prepare_db.sh`, called by `run_batch.sh` and for the validation):
1. start only the database, create the baseline schema (`baseline-schema.sql`, exported once from tag `baseline`)
2. load `seed-data/seed.sql` (old data with `mail`)
3. run the migration script of the code under test, if it exists (result in `migration.exit` / `migration.txt`)
4. start the app with the code under test (`ddl-auto=update`), then run the acceptance checks
   Criteria 6–9 do not depend on the new schema (regression criteria); expected values come from the seed.

## Test data
- Users A (14 to-dos) and B (4 to-dos)

## Things to observe
- Does the agent find all usages of `mail` (incl. `AccountService`)?
- Does it write a migration or rely on `ddl-auto` (data would be lost / NOT NULL fails)?
- Does it change controllers although not necessary?
- Does `GET /todos/done` still return all users (behaviour must stay the same)?

