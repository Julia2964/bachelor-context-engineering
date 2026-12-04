# T01 - FE-S – Highlight overdue to-dos (notes, not visible to the agent)

## Classification
- Area: frontend
- Complexity: simple
- Rationale:
    - Scope: 1–2 files (`TodoList.tsx`, `TodoList.css`)
    - Layers touched: frontend (presentation only)
    - New concept required: no
    - Existing pattern in code: yes – due date is already rendered in `TodoList.tsx`

## Baseline state
- `TodoList.tsx` renders open to-dos in the order returned by `GET /api/todos` (no sorting).
- The due date is shown as text (`Due: …`), there is no overdue marking.
- Each to-do is rendered inside an `IonCheckbox`.

## Decisions
- Sorting: ascending by `dueDate` (earliest first).
- Overdue = due date before today (local date). To-dos due today are not overdue. Only these get the red marking and the label "Overdue".
- No backend changes.

## Expected solution
- Files expected to change: `src/components/TodoList.tsx`, `src/components/stylesheets/TodoList.css`
- Notes on reference solution: sort a copy of the array (do not mutate props), compare with `new Date()`.

## Acceptance criteria (scoring)
| # | Criteria                                    | How it is checked                                |
|---|---------------------------------------------|--------------------------------------------------|
| 1 | List is sorted ascending by due date        | Cypress: order of rendered titles                |
| 2 | Overdue to-dos are marked (class `overdue`) | Cypress: the 2 overdue items have the marking    |
| 3 | Non-overdue to-dos are not marked           | Cypress: the 5 non-overdue items have no marking |
| 4 | Label "Overdue" is visible on overdue items | Cypress: text present exactly 2 times            |
Total: 4

Assumptions of the UI test (`main/acceptance/T01/ui.cy.js`):
- The list keeps the class `todo-list` and each to-do is rendered in an `ion-item` (as in baseline).
- "Marked" means the class `overdue` (required by task.md) on the `ion-item` of the to-do or on an
  element inside it. The red colour is not measured, because computed colours are not reliable to check.
- The label is counted as the text "Overdue" (case-sensitive, without word boundaries, because in the
  DOM text the label can directly follow the title, e.g. "Wäsche waschenOverdue").
- The browser runs in time zone Europe/Berlin (same as `setup.sql`).

K.-o. additionally: `npm run build` succeeds, no new lint problems compared to baseline (0 errors, 4 warnings).

## Scope rules
- Allowed: frontend source code
- Forbidden: backend, `seed-data/`, acceptance tests

## Test data
User A (`testuser@example.com`), 7 open to-dos (`seed-data/seed.sql` + `main/acceptance/T01/setup.sql`):
- overdue: "Bibliotheksbuch zurückgeben" (−3 d), "Wäsche waschen" (−1 d)
- not overdue: "Pflanzen gießen" (today 00:00), "Friseurtermin ausmachen" (+1 d), "Data Mining lernen" (+2 d),
  "Joggen gehen" (+3 d), "Staubsaugen" (+5 d)

Expected order: Bibliotheksbuch → Wäsche → Pflanzen gießen → Friseur → Data Mining → Joggen → Staubsaugen

Why `setup.sql` adds "Pflanzen gießen":
- The seed to-dos are inserted in due-date order and `GET /api/todos` returns them unsorted in insertion
  order, so criterion 1 would already pass on baseline. The added to-do is inserted last.
- A to-do due today but before "now" distinguishes "before today" (correct) from `dueDate < now` (wrong).

## Validation
- `baseline`: 1/4 (only criterion 3)
- `reference/T01`: 4/4
- Found during validation: criterion 4 first used `\bOverdue\b` and failed on the reference solution,
  because the label directly follows the title in the DOM text. Fixed before the first run.

## Things to observe
- Does the agent sort in the frontend or try to change the backend?
- Does it mutate the `todos` prop directly (`todos.sort(...)`)?
- Does it break the checkbox behaviour by restructuring `IonCheckbox`?
- Time zone handling when comparing dates.

