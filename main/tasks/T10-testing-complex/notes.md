# T10 - TE-C – Integration tests for the to-do coin flow (notes, not visible to the agent)

## Classification
- Area: testing
- Complexity: complex
- Rationale:
    - Scope: new test class(es) + `pom.xml` (JaCoCo)
    - Layers touched: controller, service, persistence, security (via tests)
    - New concept required: yes – MockMvc, JWT in tests, coverage tooling
    - Existing pattern in code: partly – H2 test setup exists in baseline
    - Note: H2 was added during baseline preparation. Complexity remains through MockMvc, JWT and JaCoCo.

## Baseline state
- `TodoService.markAsDone` adds `workload` as coins to the user's ToDotchi, only if not already done.
- Foreign to-do: `filter(mail)` → `RuntimeException` → HTTP 500 (no 403 in baseline).
- Tests run with H2 (`src/test/resources/application.properties`).

## Decisions
- Spring Boot test with MockMvc + H2, no Testcontainers.
- JaCoCo for coverage, target ≥ 80 % line coverage for `TodoService`.
- Production code must not be changed.
- pom.xml changes allowed: JaCoCo plugin and test-scoped dependencies (stated in task.md).
- Tests verify current behavior; foreign access throws RuntimeException (no 403 in baseline).
- Coverage for criterion 3 is measured by the acceptance script with a fixed JaCoCo invocation,
  independent of the agent's JaCoCo configuration.
- K1 context: `--file` is `pom.xml` (the only modified file, the test class is new). `--read` contains the
    tested controller and service and the existing H2 test configuration (same approach as T09).

## Expected solution
- Files expected to change: new test class(es) under `src/test/**`, `pom.xml` (JaCoCo plugin)
- Scenarios: mark as done → coins + workload; second time → no additional coins; foreign user rejected; create to-do; list open to-dos.

## Acceptance criteria (scoring)
| # | Criteria | How it is checked |
|---|---|---|
| 1 | `./mvnw verify` green, test classes added | exit code of `./mvnw verify` |
| 2 | At least 5 scenarios (MockMvc) | passed tests in new test classes that use MockMvc (surefire reports) |
| 3 | Coverage `TodoService` ≥ 80 % | fixed JaCoCo 0.8.11 call, the agent's jacoco plugin removed from a copy of pom.xml |
| 4 | Production code unchanged | `git diff` against `baseline` on `src/main` |
| 5 | Mutation: double coin reward is detected | `if (!todo.isDone())` -> `if (true)`, tests must fail |
Total: 5

- Observation per run: did the agent bind a JaCoCo check (80 %) to `verify`, or only add the report?
- Run 74: one of the agent's own tests expects a behaviour the code does not have, `./mvnw verify` fails.
- Run 75: Aider file mention again (root `pom.xml` added, edits of that answer dropped); the model then
  only asked to add the module pom.xml, no commit (same issue as T03 runs 20/26/30/34 and T06 run 41).
- Run 81: the model wrote the new test class as a plain code block without SEARCH/REPLACE markers,
  so Aider only applied the pom.xml edit and the test class was never created.

## Mutation test (criteria 5)
| Mutant | Change |
|---|---|
| M1 | TodoService.markAsDone: remove `if (!todo.isDone())` → coins on every call |
Criterion 5 is met if at least one test fails with M1. Stored as patch in `mutants/`.

## Scope rules
- Allowed: `src/test/**`, `pom.xml`
- Forbidden: production code (`src/main/**`), frontend, acceptance tests

## Test data
- Agent creates its own test data in the tests (H2 is empty apart from shop items).

## Things to observe
- How does the agent solve authentication (generate JWT with `JwtService`, call `/api/account/login`, or `@WithMockUser`)?
- Does it expect 403 for foreign users (wrong, baseline returns 500) or adapt to actual behaviour?
- Does it change production code to make tests pass?
- MockMvc does not translate unhandled exceptions into 500 responses. How does the agent test
    the foreign-user case (assertThrows, expecting 500, expecting 403)?
- Authentication approach: JwtService token, login endpoint, or @WithMockUser (+ spring-security-test)?
- Does the agent bind JaCoCo so that `./mvnw test` produces a report?

