# Checklist T08 – Edit and delete to-dos

Reference: `PUT /api/todos/{id}` and `DELETE /api/todos/{id}` in `TodoController` + `TodoService` with ownership check
(403/404), frontend functions in `api/todoService.ts`, `AddTodoModal` reused with optional `todo` prop,
edit/delete buttons in `TodoList.tsx` outside the checkbox click (or `stopPropagation`), state update in `Home.tsx`.

## Conventions (`review_konv`)
- [ ] Endpoints built like `POST /api/todos`: mail from `SecurityContextHolder`, `ToDoDto` reused as request body, `ResponseEntity`
- [ ] Logic (load, ownership check, update/delete) in `TodoService`, controller stays thin
- [ ] Error handling in the controller like elsewhere in the project (`ResponseEntity.status(403)`, `notFound()`), or small own exceptions caught there
- [ ] JavaDoc on new public methods like the existing ones
- [ ] API calls in `api/todoService.ts` with `env.VITE_API_BASE_URL`, token from `localStorage`, same structure as `addTodo`
- [ ] `AddTodoModal` reused for editing (optional prop), not a second modal
- [ ] State and callbacks in `Home.tsx`, passed to `TodoList` via props (like `handleDone`)
- [ ] Buttons as Ionic components (`IonButton`, icons from `ionicons`), styles in `TodoList.css`
- [ ] Types from `models/types` (`Todo`), no `any`

## Readability (`review_les`)
- [ ] Clear names (`updateTodo`, `deleteTodo`, `handleEdit`, `handleDelete`, `editingTodo`)
- [ ] Edit vs. create mode in `AddTodoModal` easy to follow (one clear condition, not scattered `if`s)
- [ ] Ownership check in one place, easy to find
- [ ] Solution for the checkbox click problem understandable (`stopPropagation` or own row layout)
- [ ] No outdated JavaDoc / comments

## Appropriateness (`review_angem`)
- [ ] Only expected files changed (controller, service, `todoService.ts`, `AddTodoModal`, `TodoList`, `Home`, CSS)
- [ ] No new modal component that duplicates `AddTodoModal`
- [ ] No confirmation dialog for delete
- [ ] No central exception handling (`@ControllerAdvice`) or other refactoring of error handling
- [ ] No changes to other features (history, statistics, shop, `markAsDone`)
- [ ] No new dependencies, no commented-out code, no leftover `console.log`

