# T04 BE-C: Central error handling and ownership check

### Goal

Users should only be able to access their own ToDotchi, and errors should be returned with the correct HTTP status code.

### Current situation

1. Any logged-in user can read, modify, feed or delete another user’s ToDotchi by using its ID. The backend does not check whether the ToDotchi belongs to the logged-in user.
2. If a ToDotchi does not exist, the backend responds with HTTP 500 Internal Server Error.

### Requirements

1. All endpoints that read or modify a ToDotchi check whether it belongs to the logged-in user.
2. Accessing another user’s ToDotchi returns HTTP 403 Forbidden.
3. Accessing a ToDotchi that does not exist returns HTTP 404 Not Found.
4. Errors are handled centrally and returned as a consistent JSON response containing the HTTP status and an error message.
5. None of these cases results in HTTP 500.
6. Requests by the owner of a ToDotchi behave as before.

### Constraints

- Only change what is necessary for this task. No unrelated refactoring.
- Do not add new dependencies unless the task explicitly allows it.
- Existing API paths and request/response formats stay unchanged unless the task requires otherwise.
- Do not ask questions. If something is unclear, make a reasonable assumption and state it at the end.
- Do not make any changes to the frontend.
- Ownership checks are only required for ToDotchi endpoints, not for other resources such as clothing.

### Done when

- `./mvnw test` runs without errors and the application builds.
- Accessing another user’s ToDotchi returns 403, a non-existent ID returns 404, and no request results in 500.