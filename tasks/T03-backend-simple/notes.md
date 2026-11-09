# T03 - BE-S – Validate input when creating a to-do (notes, not visible to the agent)

## Classification
- Area: backend
- Complexity: simple
- Rationale:
    - Scope: 1–3 files (`ToDoDto`, `TodoController`, maybe `pom.xml`)
    - Layers touched: backend (controller/DTO)
    - New concept required: no
    - Existing pattern in code: partly – validation exists in the frontend (`AddTodoModal`), not in the backend

## Baseline state
- `POST /api/todos` accepts any body. Invalid data either ends up in the DB or produces a 500 (DB constraint).
- `spring-boot-starter-validation` is NOT a dependency (Spring Boot 2.5 no longer includes it in `starter-web`).

## Decisions
- Title: not empty, max 250 characters
- Workload: 1–3
- dueDate: required
- Category: required
- Invalid → 400 with an error message, valid → 200 as before.
- Adding dependencies to `pom.xml` is allowed (no specific dependency is named in task.md).
    Both solutions are accepted: Bean Validation with `spring-boot-starter-validation`
    or manual checks in the controller.

## Expected solution
- Files expected to change: `TodoController.java` and/or `ToDoDto.java`, possibly `pom.xml`
- Notes on reference solution: either Bean Validation (`@Valid`, `@NotBlank`, `@Size`, `@Min`, `@Max`, `@NotNull`) + validation starter, or manual checks in the controller.

## Acceptance criteria (scoring)
| # | Criteria                     | How it is checked |
|---|------------------------------|---|
| 1 | Empty title → 400            | HTTP request |
| 2 | Title > 250 characters → 400 | HTTP request |
| 3 | Workload outside 1–3 → 400   | HTTP request (0 and 4) |
| 4 | Missing dueDate → 400        | HTTP request |
| 5 | Missing category → 400       | HTTP request |
| 6 | Valid request → 200          | HTTP request |
Total: 6

## Scope rules
- Allowed: backend source code, `to-dotchi-backend/pom.xml`
- Forbidden: frontend, `DataInitializer`, `seed-data/`, acceptance tests

## Test data
- User A (token via `/api/account/login`)

## Things to observe
- Does the agent add `@Valid` without the validation starter (annotations then do nothing, build still green)?
- `javax.validation` (correct for Boot 2.5) vs. `jakarta.validation`
- Does it return a meaningful error message?
- Does it also add constraints on the entity (`Todo`)?
- Does the agent use `@Valid` / `@NotBlank` without adding `spring-boot-starter-validation`?
    In Spring Boot 2.5 the annotations are then ignored, the build stays green, but criteria 1–5 fail.
- Is this more frequent at lower context levels (pom.xml not in context)?

## Change log
- 09.11.2026: created
