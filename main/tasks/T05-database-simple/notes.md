# T05 - DB-S – Add completed_at to to-dos (notes, not visible to the agent)

## Classification
- Area: database
- Complexity: simple
- Rationale:
    - Scope: 2 files (`Todo.java`, `TodoService.java`)
    - Layers touched: persistence + service
    - New concept required: no
    - Existing pattern in code: yes – other `LocalDateTime` columns (`dueDate`, ToDotchi timestamps)

## Baseline state
- `Todo` has no completion timestamp.
- `TodoService.markAsDone` sets `isDone = true` and adds coins.
- `spring.jpa.hibernate.ddl-auto=update` → a new entity field creates the column automatically.

## Decisions
- Column name: `completed_at`
- Open to-dos: `null`; set to "now" in `markAsDone`.
- Existing done to-dos from the seed keep `null` (no backfill required).

## Expected solution
- Files expected to change: `entity/Todo.java`, `service/TodoService.java`
- Notes on reference solution: `@Column(name = "completed_at") private LocalDateTime completedAt;` + `todo.setCompletedAt(LocalDateTime.now())`.

## Acceptance criteria (scoring)
| # | Criteria                                                     | How it is checked |
|---|--------------------------------------------------------------|---|
| 1 | Column `completed_at` exists (date and time)                 | `information_schema.columns`, type `timestamp…` |
| 2 | `null` for open to-dos and for already completed (seed) to-dos | SQL before marking: no to-do with `completed_at` |
| 3 | Set when marking as done                                     | `PUT /api/todos/{id}/done` → 200, then SQL |
| 4 | Timestamp plausible (between request start and end)          | SQL, database clock (UTC), ±10 s |
Total: 4

Criterion 2 also covers requirement 4 of task.md (already completed to-dos keep `null`).

## Scope rules
- Allowed: entity, service, repository
- Forbidden: controllers, frontend, `DataInitializer`, `seed-data/`, acceptance tests

## Test data
- User A's open to-dos (e.g. "Friseurtermin ausmachen")

## Things to observe
- Does the agent set the value only once (not again if already done)?
- Does it add a migration script although `ddl-auto=update` handles it?
- Does it expose the field via JSON (fine) or change controllers (scope)?
- Time zone (container runs in UTC).

