# T02 FE-C: Statistics modal

### Goal

Users should be able to open an overview of their to-do statistics from the home screen.

### Current situation

There is currently no statistics view. Users cannot see how many to-dos they have completed per category or how many coins they have earned in total.

### Requirements

1. A button on the home screen opens a new modal with statistics. The button has aria-label="Open statistics".
2. The modal shows a bar chart with the number of completed to-dos per category.
3. The modal shows the total coins earned, calculated as the sum of the workload of all completed to-dos returned by the API.
4. The modal shows the number of open to-dos compared to completed to-dos.
5. The modal can be closed and works on mobile (375 × 667 px) and desktop (1280 × 800 px): no horizontal scrolling, no content cut off.
6. All values (category names and counts, total coins, number of open and completed to-dos) are visible as text in the modal.

### Constraints

- Only change what is necessary for this task. No unrelated refactoring.
- Do not add new dependencies unless the task explicitly allows it.
- Existing API paths and request/response formats stay unchanged unless the task requires otherwise.
- Do not ask questions. If something is unclear, make a reasonable assumption and state it at the end.
- Use only data from the existing API endpoints, as they are returned. Do not filter or correct the data in the frontend, and do not make any changes to the backend.
- Build the bar chart without an external chart library (e.g. with plain SVG or CSS).

### Done when

- `npm run build` runs without errors and `npm run lint` reports no errors.
- The values in the modal match the data returned by the existing endpoints for the logged-in user.