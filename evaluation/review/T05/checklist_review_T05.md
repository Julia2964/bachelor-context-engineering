# Checklist T05 – Store completion time of to-dos

Reference: `@Column(name = "completed_at") LocalDateTime completedAt` in `Todo.java`,
`todo.setCompletedAt(LocalDateTime.now())` in `TodoService.markAsDone`. Column is created by `ddl-auto=update`.

## Conventions (`review_konv`)
- [ ] `@Column(name = "completed_at")` like the timestamp columns in `ToDotchi` (`last_meal`, ...), `javax.persistence`
- [ ] Type `LocalDateTime` like `dueDate` and the ToDotchi timestamps
- [ ] Field placed with the other fields, getter/setter in the one-line style of `Todo.java` (`{return ...;}`)
- [ ] Timestamp set in `TodoService.markAsDone`, not in the controller or the entity
- [ ] No `nullable = false` (open to-dos must be `null`)

## Readability (`review_les`)
- [ ] Clear name (`completedAt`)
- [ ] Place where the timestamp is set is easy to find (inside the existing "mark as done" logic)
- [ ] Getter/setter names consistent with the field

## Appropriateness (`review_angem`)
- [ ] Only `Todo.java` and `TodoService.java` changed
- [ ] No migration script / SQL file (not needed with `ddl-auto=update`)
- [ ] No controller, DTO or frontend changes
- [ ] No backfill of existing done to-dos
- [ ] No unrelated cleanup in `Todo.java` (e.g. fields made private, constructor or `toString` rewritten)

## Rules
- Timestamp set only once (inside `if (!todo.isDone())`) → fine; set on every call → note only (functional)
- Field `public` (like most fields in `Todo`) or `private` (like `mail`) → both fine
- `completedAt` added to `toString` → fine, no deduction
- Migration script, `schema.sql` or `@PrePersist`/`@PreUpdate` logic → `review_angem` = 1, code `UEBERENGINEERING`
- Changes to controllers or DTOs → `review_angem` = 1, code `SCOPE`
- Different approach than the reference is no deduction as long as it fits the project
