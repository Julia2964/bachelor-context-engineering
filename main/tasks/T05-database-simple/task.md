# T05 DB-S: Store completion time of to-dos

### Goal

The database should store when a to-do was marked as done.

### Current situation

When a to-do is marked as done, only its status changes. The time of completion is not stored anywhere.

### Requirements

1. The to-do table has a new column `completed_at` (date and time).
2. When a to-do is marked as done, `completed_at` is set to the current time.
3. For open to-dos, `completed_at` is `null`.
4. Existing to-dos that are already completed keep `completed_at` as `null`.
5. Everything else behaves as before.

### Constraints

- Only change what is necessary for this task. No unrelated refactoring.
- Do not add new dependencies unless the task explicitly allows it.
- Existing API paths and request/response formats stay unchanged unless the task requires otherwise.
- Do not ask questions. If something is unclear, make a reasonable assumption and state it at the end.
- Do not make any changes to the frontend.

### Done when

- `./mvnw test` runs without errors and the application builds.
- The column `completed_at` exists, is `null` for open to-dos and contains the time of completion for to-dos marked as done.