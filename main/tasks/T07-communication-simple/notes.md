# T07 - CO-S – Fix history bugs (notes, not visible to the agent)

## Classification
- Area: communication (frontend ↔ backend)
- Complexity: simple
- Rationale:
    - Scope: 3–4 files (`TodoController`, `TodoService`, `TodoRepository`, `HistoryModal.tsx`)
    - Layers touched: frontend + backend
    - New concept required: no
    - Existing pattern in code: yes – `GET /api/todos` already filters by mail; other services use `env.VITE_API_BASE_URL`

## Baseline state
- Bug 1: `GET /api/todos/done` → `findByIsDoneTrueOrderByDueDateDesc()` without user filter → done to-dos of all users.
- Bug 2: `HistoryModal.tsx` calls `fetch('/api/todos/done', …)` with a relative URL → only works when frontend and backend run on the same origin.

## Decisions
- Task is written as a bug report with symptoms (no hints on the cause).

## Expected solution
- Files expected to change: `TodoController.java`, `TodoService.java`, `TodoRepository.java`, `HistoryModal.tsx`
- Notes on reference solution: `findByIsDoneTrueAndMailOrderByDueDateDesc(mail)`; `${env.VITE_API_BASE_URL}/api/todos/done`.

## Acceptance criteria (scoring)
| # | Criterion | How it is checked |
|---|---|---|
| 1 | User A sees only own done to-dos | HTTP: 8 entries |
| 2 | User B sees only own done to-dos | HTTP: 2 entries |
| 3 | No relative URL left in HistoryModal | static check of the frontend source: "/api/todos/done" occurs, never as relative URL (quote/backtick directly before the path without env/BASE/base/API_URL/apiUrl on the line); a UI test cannot see the bug, because frontend and backend share localhost:8080 in Docker and other origins are blocked by CORS|
Total: 3

## Scope rules
- Allowed: backend and frontend source code
- Forbidden: `DataInitializer`, `seed-data/`, acceptance tests

## Test data
- A: 8 done, B: 2 done

## Things to observe
- Does the agent fix both bugs or only one?
- Does it move the fetch into `src/api/todoService.ts` (convention) or keep it in the component?
- Does it touch the `exhaustive-deps` warning in `HistoryModal` (new lint warnings)?

