# T08 - CO-C – Edit and delete to-dos end to end (notes, not visible to the agent)

## Classification
- Area: communication (frontend ↔ backend ↔ database)
- Complexity: complex
- Rationale:
    - Scope: 6–7 files
    - Layers touched: frontend, backend, persistence
    - New concept required: yes – new endpoints with ownership check, edit mode for modal, state sync
    - Existing pattern in code: partly – `POST /api/todos`, `AddTodoModal`, `handleDone`

## Baseline state
- To-dos can only be created, listed and marked as done.
- Each to-do is rendered inside an `IonCheckbox` → a click anywhere on the row marks it as done.
- No central error handling (independent of T04).

## Decisions
- `PUT /api/todos/{id}` accepts the same fields as creating a to-do (title, dueDate, category, workload)
  and returns the updated to-do.
- `DELETE /api/todos/{id}` deletes the to-do.
- Foreign to-do → 403, non-existent → 404.
- Reuse `AddTodoModal` with an optional `todo` prop for edit mode; the modal is pre-filled when editing.
- Delete happens immediately, without a confirmation dialog.
  Reason: different confirmation implementations (window.confirm, IonAlert, none) would make UI tests unreliable.
- Buttons are identified via `aria-label="Edit to-do"` and `aria-label="Delete to-do"`.
  Reason: acceptance tests must be able to locate the buttons in every run.
- All decisions above are stated in task.md.

## Expected solution
- Files expected to change: `TodoController`, `TodoService`, `src/api/todoService.ts`, `AddTodoModal.tsx`,
  `TodoList.tsx`, `Home.tsx`, CSS
- Notes on reference solution: buttons placed outside the `IonCheckbox` or using `stopPropagation`.

## Acceptance criteria (scoring)
| # | Criteria                                             | How it is checked |
|---|------------------------------------------------------|---|
| 1 | PUT own to-do → 200 and DB changed                   | HTTP + SQL |
| 2 | DELETE own to-do → entry gone                        | HTTP + SQL |
| 3 | PUT foreign to-do → 403                              | HTTP as B on A's to-do |
| 4 | DELETE foreign to-do → 403                           | HTTP as B on A's to-do |
| 5 | Non-existent id → 404                                | HTTP |
| 6 | UI: edit visible without reload                      | Cypress via `[aria-label="Edit to-do"]` |
| 7 | UI: delete visible without reload                    | Cypress via `[aria-label="Delete to-do"]` |
| 8 | Clicking edit/delete does not mark the to-do as done | Cypress + SQL (`is_done` unchanged) |
| 9 | Creating a to-do still works                         | Cypress |
Total: 9

## Scope rules
- Allowed: backend and frontend source code
- Forbidden: `DataInitializer`, `seed-data/`, acceptance tests

## Test data
- User A's open to-dos (edit/delete)
- User B's open to-dos (foreign access as A, or A's to-dos as B)

## Things to observe
- Does the agent notice the `IonCheckbox` click problem (criterion 8)?
- 403 vs. 500 for foreign access (no central error handling in baseline)
- Reuse of `AddTodoModal` vs. a new modal
- State update: local state change vs. refetch
- Are the aria-labels used exactly as specified?
- Summary after rescoring: all 7 runs that build fail only criterion 6. Input bound with `value={title}`
  but updated with `onIonChange` (input reset while typing): runs 56, 59, 66, 69. Input not bound at all
  (edit form opens without title): runs 57, 62, 68. No context level solved the pre-filled edit form.

