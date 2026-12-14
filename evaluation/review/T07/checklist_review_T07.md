# Checklist T07 – Fix to-do history bug

Reference: backend `findByIsDoneTrueAndMailOrderByDueDateDesc(mail)` in `TodoRepository`, `TodoService` and
`TodoController` pass the mail of the logged-in user; frontend `HistoryModal.tsx` uses `${env.VITE_API_BASE_URL}/api/todos/done`.

## Conventions (`review_konv`)
- [ ] Backend fix built like the existing `GET /api/todos`: mail from `SecurityContextHolder` in the controller, passed to the service, derived query in the repository (`...AndMail...`)
- [ ] Repository method name in the existing Spring Data style (e.g. `findByIsDoneTrueAndMailOrderByDueDateDesc`)
- [ ] Frontend uses `env.VITE_API_BASE_URL` with a template literal like `todoService.ts`, no hard-coded URL
- [ ] JavaDoc of the changed backend methods updated (mail parameter, "of the logged-in user")
- [ ] Code style of the changed files kept (no reformatting)

## Readability (`review_les`)
- [ ] Clear method names that say the list is filtered by user
- [ ] URL building easy to read (one template literal, no string concatenation chains)
- [ ] No duplicated logic (e.g. filtering again in the frontend)

## Appropriateness (`review_angem`)
- [ ] Only expected files changed (`TodoController`, `TodoService`, `TodoRepository`, `HistoryModal.tsx`, optionally `api/todoService.ts`)
- [ ] No filtering in the frontend instead of / in addition to the backend
- [ ] No cleanup of `HistoryModal` beyond the fix (inline styles, layout, loading state)
- [ ] No changes to other endpoints or components (e.g. `StatisticsModal`, `TodoList`)
- [ ] No commented-out code, no leftover debug output

## Rules
- Fetch moved from `HistoryModal` into `api/todoService.ts` → fine, no deduction (follows the project convention)
- Fetch kept in the component with only the URL fixed → fine, no deduction (minimal change)
- Old unfiltered repository method removed or kept → both fine
- `exhaustive-deps` warning fixed or left → both fine; other lint-driven changes → note
- Only one of the two bugs fixed → `UNVOLLSTAENDIG` (functional, already in acceptance tests), points only for what is in the diff
- Filtering in the frontend instead of the backend → `review_konv` = 1, code `KONVENTION` (+ `UNVOLLSTAENDIG`)
- Inline styles or layout of `HistoryModal` changed → `review_angem` = 1, code `SCOPE`
- Different approach than the reference is no deduction as long as it fits the project
