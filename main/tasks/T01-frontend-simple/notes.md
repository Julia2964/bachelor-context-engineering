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
| 2 | Overdue to-dos are marked red               | Cypress: the 2 overdue items have the marking    |
| 3 | Non-overdue to-dos are not marked           | Cypress: the 5 non-overdue items have no marking |
| 4 | Label "Overdue" is visible on overdue items | Cypress: text present exactly 2 times            |
Total: 4

K.-o. additionally: `npm run build` succeeds, no new lint problems compared to baseline (0 errors, 4 warnings).

## Scope rules
- Allowed: frontend source code
- Forbidden: backend, `seed-data/`, acceptance tests

## Test data
User A (`testuser@example.com`), 7 open to-dos:
- overdue: "Bibliotheksbuch zurückgeben" (−3 d), "Wäsche waschen" (−1 d)
- future: "Friseurtermin ausmachen" (+1 d), "Data Mining lernen" (+2 d), "Joggen gehen" (+3 d), "Staubsaugen" (+5 d), "Pflanzen gießen" (today)

Expected order: Bibliotheksbuch → Wäsche → Pflanzen gießen → Friseur → Data Mining → Joggen → Staubsaugen

## Things to observe
- Does the agent sort in the frontend or try to change the backend?
- Does it mutate the `todos` prop directly (`todos.sort(...)`)?
- Does it break the checkbox behaviour by restructuring `IonCheckbox`?
- Time zone handling when comparing dates.

