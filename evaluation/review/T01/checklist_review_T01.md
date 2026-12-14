# Checklist T01 – Highlight overdue to-dos

Reference: `TodoList.tsx` + `TodoList.css`, sort a copy, compare due date with start of today.

## Conventions (`review_konv`)
- [ ] Sorting on a copy (`[...todos]`), props not mutated
- [ ] `IonList` / `IonItem` / `IonCheckbox` structure unchanged
- [ ] Styles in `TodoList.css`, no new inline styles
- [ ] `Todo` type used, no `any`
- [ ] Naming and formatting like the rest of the file

## Readability (`review_les`)
- [ ] Clear names (`isOverdue`, `sortedTodos`, ...)
- [ ] Date comparison understandable at first reading
- [ ] Non-obvious logic (regex, tricks) is explained

## Appropriateness (`review_angem`)
- [ ] Only the two expected files changed
- [ ] No own date parser, no extra files, no refactoring
- [ ] Date logic compact (no long chain of helper variables)
- [ ] No commented-out code, no `console.log`
