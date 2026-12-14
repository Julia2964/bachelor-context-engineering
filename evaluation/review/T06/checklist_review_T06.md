# Checklist T06 – Link to-dos to accounts via foreign key

Reference: `@ManyToOne Account account` with `@JoinColumn(name = "account_id", nullable = false)` in `Todo.java`,
repository methods via account instead of mail, `TodoService` + `AccountService` adjusted,
SQL script `db/migrate-todo-account.sql` (add column → UPDATE from mail → NOT NULL + FK → drop mail).

## Conventions (`review_konv`)
- [ ] Relation built like the existing ones (`ToDotchi.owner`, `Closet`): `@ManyToOne`, `@JoinColumn(..., nullable = false)`, `javax.persistence`
- [ ] Repository methods as Spring Data derived queries in the existing naming style (e.g. `findByIsDoneFalseAndAccount`, `deleteByAccount`)
- [ ] Account looked up via the existing `AccountRepository` / `AccountService` (e.g. `findByMail`), no own lookup logic
- [ ] Logic stays in the service layer, controllers unchanged
- [ ] Getter/setter and field style of `Todo.java` kept

## Readability (`review_les`)
- [ ] Clear names (`account`, `findBy...Account`)
- [ ] Migration script easy to follow: steps in a sensible order, short comments
- [ ] Service methods still easy to read (no long chains to get from mail to account in every method)
- [ ] No leftover references to `mail` in names, comments or JavaDoc

## Appropriateness (`review_angem`)
- [ ] Only expected files changed (`Todo`, `TodoRepository`, `TodoService`, `AccountService`, SQL script)
- [ ] One migration script at the given path, no Flyway/Liquibase, no `schema.sql` / `data.sql`
- [ ] `toDotchi` field in `Todo` unchanged
- [ ] No changes to controllers, DTOs, `DataInitializer` or seed data
- [ ] No extra changes to `Account` (e.g. `@OneToMany List<Todo>`) unless needed
- [ ] No commented-out code (e.g. old `mail` field left as comment)

## Rules
- Account in JSON responses: `@JsonIgnore` or similar on the new field → fine (keeps responses as before);
  account fully serialized → note (functional, checked by acceptance tests 6–8)
- `@ManyToOne(fetch = LAZY)` or default → both fine
- Migration script with `IF EXISTS` / `IF NOT EXISTS` or a transaction → fine, no deduction
- `@OneToMany` on `Account` added without need → `review_angem` = 1, code `UEBERENGINEERING`
- Controller or DTO changes → `review_angem` = 1, code `SCOPE`
- `toDotchi` field changed or removed → `review_angem` = 1, code `SCOPE`
- `mail` lookups left in place (e.g. repository still uses `mail`) → note + `UNVOLLSTAENDIG` / `KONTEXT_FALSCH`
- Different approach than the reference is no deduction as long as it fits the project
