# T09 TE-S: Unit tests for ToDotchi status calculation

### Goal

The calculation of the current ToDotchi status values should be covered by unit tests.

### Current situation

The backend calculates the current status values of a ToDotchi (e.g. hunger and sport) from stored timestamps. There are currently no tests for this logic.

### Requirements

1. Write unit tests for all methods that calculate the current status values of a ToDotchi.
2. Each method is tested with these cases: timestamp is `null`, 0 hours ago, 3 hours ago, and more than 5 hours ago.
3. The tests verify the current behavior of the code.
4. The tests run without a database and without starting the application.

### Constraints

- Only change what is necessary for this task. No unrelated refactoring.
- Do not add new dependencies unless the task explicitly allows it.
- Existing API paths and request/response formats stay unchanged unless the task requires otherwise.
- Do not ask questions. If something is unclear, make a reasonable assumption and state it at the end.
- Do not change production code. If you notice unexpected behavior, document it in a comment in the test and mention it at the end.

### Done when

- `./mvnw test` runs without errors.
- All status calculation methods are tested with the four cases above.