# T01 FE-S: Highlight overdue To-Dos

### Goal

Users should immediately see which to-dos are overdue and which are due next.

### Current situation

The to-do list is not sorted by due date, and overdue to-dos look the same as all other to-dos.

### Requirements

1. The to-do list is sorted by due date in ascending order (earliest first).
2. A to-do is overdue if its due date is before today. To-dos due today are not overdue.
3. Overdue to-dos are visually highlighted in red andn have the CSS class 'overdue'.
4. Overdue to-dos show the label “Overdue”.
5. All other to-dos are displayed as before.

### Constraints

- Only change what is necessary for this task. No unrelated refactoring.
- Do not add new dependencies unless the task explicitly allows it.
- Existing API paths and request/response formats stay unchanged unless the task requires otherwise.
- Do not ask questions. If something is unclear, make a reasonable assumption and state it at the end.
- Do not make any changes to the backend.

### Done when

- `npm run build` runs without errors and `npm run lint` reports no errors.
- The list is sorted by due date and only to-dos with a due date before today are marked as overdue.