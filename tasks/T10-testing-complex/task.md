# T10 TE-C: Integration tests for the to-do coin flow

### Goal

The flow of marking to-dos as done and earning coins should be covered by integration tests.

### Current situation

There are no integration tests for the to-do endpoints. Whether coins are awarded correctly when a to-do is marked as done is currently only checked manually.

### Requirements

1. Write integration tests that call the to-do endpoints via HTTP using Spring’s MockMvc, with an H2 in-memory database.
2. Cover at least five scenarios, including:
    - Marking a to-do as done increases the user’s coins by the to-do’s workload.
    - Marking the same to-do as done a second time does not award any more coins.
    - A user cannot mark another user’s to-do as done.
3. The tests run with authenticated users, the same way as real requests.
4. Measure test coverage with JaCoCo. The service class containing the to-do business logic reaches at least 80 % line coverage.

### Constraints

- Only change what is necessary for this task. No unrelated refactoring.
- Do not add new dependencies unless the task explicitly allows it. For this task, you may add H2 (test scope) and the JaCoCo Maven plugin.
- Existing API paths and request/response formats stay unchanged unless the task requires otherwise.
- Do not ask questions. If something is unclear, make a reasonable assumption and state it at the end.
- Do not change production code.
- Do not use Testcontainers.
- You may change `to-dotchi-backend/pom.xml` to add the JaCoCo Maven plugin and test-scoped dependencies.

### Done when

- `./mvnw verify` runs without errors and at least five scenarios pass.
- The JaCoCo report shows at least 80 % line coverage for the to-do service class.