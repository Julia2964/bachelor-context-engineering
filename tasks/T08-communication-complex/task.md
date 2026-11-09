# T08 CO-C: Edit and delete to-dos

### Goal

Users should be able to edit and delete their to-dos.

### Current situation

To-dos can currently only be created, displayed and marked as done. There is no way to edit or delete them.

### Requirements

1. New endpoint `PUT /api/todos/{id}` updates the title, due date, category and workload of a to-do and returns the updated to-do.
2. New endpoint `DELETE /api/todos/{id}` deletes a to-do and returns HTTP 204 No Content.
3. Both endpoints return HTTP 403 if the to-do belongs to another user and HTTP 404 if it does not exist.
4. Each open to-do in the list has an edit button and a delete button. Completed to-dos cannot be edited or deleted.
5. The edit button opens a modal that reuses the existing form for creating a to-do, pre-filled with the current values.
6. Before deleting, the user must confirm the action.
7. After saving or deleting, the list updates immediately without reloading the page.
8. PUT /api/todos/{id} accepts the same fields as creating a to-do (title, dueDate, category, workload) and returns the updated to-do.
9. When editing, the modal is pre-filled with the current values of the to-do.
10. Each to-do has an edit button with aria-label="Edit to-do" and a delete button with aria-label="Delete to-do".
11. Deleting a to-do happens immediately, without a confirmation dialog.

### Constraints

- Only change what is necessary for this task. No unrelated refactoring.
- Do not add new dependencies unless the task explicitly allows it.
- Existing API paths and request/response formats stay unchanged unless the task requires otherwise.
- Do not ask questions. If something is unclear, make a reasonable assumption and state it at the end.

### Done when

- `./mvnw test`, `npm run build` and `npm run lint` run without errors.
- Changes are saved in the database and immediately visible in the UI, and accessing another user’s to-do returns 403.