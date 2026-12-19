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
