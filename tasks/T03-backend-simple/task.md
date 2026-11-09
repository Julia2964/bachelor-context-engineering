# T03 BE-S: Validate input when creating a to-do

### Goal

The backend should reject invalid input when a to-do is created.

### Current situation

Input is currently only validated in the frontend. A request sent directly to the endpoint for creating a to-do is accepted and saved by the backend, even if, for example, the title is empty.

### Requirements

1. `title` is required, must not be empty and must not exceed 250 characters.
2. `workload` must be an integer between 1 and 3.
3. `dueDate` is required.
4. `category` is required.
4. If any of these rules is violated, the backend responds with HTTP 400 and a JSON error response that names the invalid field.
5. Valid requests behave as before.

### Constraints

- Only change what is necessary for this task. No unrelated refactoring.
- You may add dependencies to `to-dotchi-backend/pom.xml` if they are required for this task.
- Existing API paths and request/response formats stay unchanged unless the task requires otherwise.
- Do not ask questions. If something is unclear, make a reasonable assumption and state it at the end.
- Do not make any changes to the frontend.

### Done when

- `./mvnw test` runs without errors and the application builds.
- Invalid requests return HTTP 400, valid requests still return HTTP 200.