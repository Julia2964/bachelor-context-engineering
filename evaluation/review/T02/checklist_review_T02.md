# Checklist T02 – Statistics modal

Reference: new `StatisticsModal.tsx` + CSS, button + modal state in `Home.tsx`, optionally fetch function in `todoService.ts`.
Template in the project: `HistoryModal.tsx`.

## Conventions (`review_konv`)
- [ ] API calls in `src/api/todoService.ts` (with `env.VITE_API_BASE_URL`, token from `localStorage`), not `fetch` directly in the component
- [ ] Modal built like the existing modals: `IonModal` with `isOpen` / `onDidDismiss`, `IonHeader` / `IonToolbar` / `IonTitle`, close button, `IonContent`
- [ ] Props `isOpen` / `onClose`, modal state in `Home.tsx` (`showStatisticsModal` like `showHistoryModal`)
- [ ] Own stylesheet in `components/stylesheets/`, no large inline styles
- [ ] Types from `models/types` (`Todo`, `DoneTodo`, `Category`), no `any`
- [ ] Naming and formatting like the other components

## Readability (`review_les`)
- [ ] Aggregation per category understandable (e.g. one `reduce` or loop, clear names)
- [ ] Chart calculation (bar width/height) easy to follow
- [ ] Component reasonably split (data loading, calculation, rendering not mixed into one long block)
- [ ] Non-obvious logic is explained

## Appropriateness (`review_angem`)
- [ ] Only expected files changed (new modal + CSS, `Home.tsx`, optionally `todoService.ts`)
- [ ] No new dependency, `package.json` unchanged
- [ ] No extra features (filters, animations, extra endpoints, legends beyond the task)
- [ ] No refactoring of `Home.tsx` or other modals
- [ ] No commented-out code, no leftover debug `console.log`
