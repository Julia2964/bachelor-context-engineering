# T07 CO-S: Fix to-do history bug

### Goal

The to-do history should show only the logged-in user’s completed to-dos and work regardless of where the backend is hosted.

### Current situation

Users report two bugs in the history of completed to-dos:

1. The history shows the completed to-dos of all users, not only those of the logged-in user.
2. The history only loads if frontend and backend run on the same address. If the backend runs under a different URL, the history fails to load, while all other views work.

### Requirements

1. `/api/todos/done` returns only the completed to-dos of the logged-in user.
2. The history uses the configured API base URL, the same way as the rest of the frontend.
3. Fix both bugs.
4. Everything else in the history behaves as before.

### Constraints

- Only change what is necessary for this task. No unrelated refactoring.
- Do not add new dependencies unless the task explicitly allows it.
- Existing API paths and request/response formats stay unchanged unless the task requires otherwise.
- Do not ask questions. If something is unclear, make a reasonable assumption and state it at the end.

### Done when

- `./mvnw test`, `npm run build` and `npm run lint` run without errors.
- User A only sees their own completed to-dos, and the history also loads when the API runs under a different URL.