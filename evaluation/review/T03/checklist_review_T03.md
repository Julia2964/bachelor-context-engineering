# Checklist T03 – Validate input when creating a to-do

Reference: validation for `POST /api/todos` in `ToDoDto` and/or `TodoController`, optionally `spring-boot-starter-validation` in `pom.xml`.
Both approaches are fine: Bean Validation or manual checks in the controller.

## Conventions (`review_konv`)
- [ ] `javax.validation` (Spring Boot 2.5), not `jakarta.validation`
- [ ] Error handling like the other controllers: `ResponseEntity.badRequest()` with a message
- [ ] Validation in DTO or controller, `TodoService` and `Todo` entity unchanged
- [ ] Code style of the files kept: one-line getters/setters in the DTO, JavaDoc on controller methods, constructor injection
- [ ] Dependency (if added) matches the existing `pom.xml` entries (Spring Boot starter, no version number)

## Readability (`review_les`)
- [ ] Rules easy to find (annotations on the fields or one clear validation block)
- [ ] Error messages name the field and the rule (e.g. "title must not exceed 250 characters")
- [ ] No duplicated checks (same rule as annotation and manual check)
- [ ] JavaDoc of `addTodo` updated if the behaviour changes

## Appropriateness (`review_angem`)
- [ ] Only expected files changed (`ToDoDto`, `TodoController`, optionally `pom.xml`)
- [ ] No validation of fields the task does not mention (`description`, `rewardCoins`, ...)
- [ ] Global exception handler only if needed for the field name, and only for validation errors (not for all exceptions)
- [ ] No new exception classes, error DTOs or utility classes beyond what is needed
- [ ] No commented-out code, no leftover debug output
