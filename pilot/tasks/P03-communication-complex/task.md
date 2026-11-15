# P03 CO-C: Rename the ToDotchi

### Goal

Users should be able to rename their ToDotchi.

### Current situation

Users choose a name when they create their ToDotchi. The name is shown on the home screen, but it cannot be changed afterwards.

### Requirements

1. New endpoint `PUT /api/todotchi/{id}/name` accepts a JSON body `{ "name": "..." }`, saves the new name and returns the updated ToDotchi.
2. The name is trimmed before saving. If it is empty or longer than 20 characters, the backend responds with HTTP 400 and a JSON error response.
3. Next to the name on the home screen there is a button with `aria-label="Rename ToDotchi"`. It opens an input field pre-filled with the current name and a button with `aria-label="Save name"`.
4. After saving, the new name is visible immediately without reloading the page.
5. If the backend rejects the name, an error message is shown and the old name stays visible.

### Constraints

- Only change what is necessary for this task. No unrelated refactoring.
- Do not add new dependencies unless the task explicitly allows it.
- Existing API paths and request/response formats stay unchanged unless the task requires otherwise.
- Do not ask questions. If something is unclear, make a reasonable assumption and state it at the end.
- Do not change the database schema.

### Done when

- `./mvnw test`, `npm run build` and `npm run lint` run without errors.
- A new name is saved in the database and immediately visible in the UI, and invalid names return HTTP 400.