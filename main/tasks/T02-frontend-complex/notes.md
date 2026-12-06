# T02 - FE-C – Statistics modal (notes, not visible to the agent)

## Classification
- Area: frontend
- Complexity: complex
- Rationale:
    - Scope: new component + stylesheet + integration in `Home.tsx` (3–4 files)
    - Layers touched: frontend (UI + data access via existing API services)
    - New concept required: yes – chart, combining data from 2 endpoints, responsive layout
    - Existing pattern in code: partly – other modals (`HistoryModal`, `ShopModal`) as templates

## Baseline state
- No statistics view exists.
- Data is only available via existing endpoints:
    - `GET /api/todos` → open to-dos of the logged-in user
    - `GET /api/todos/done` → done to-dos (known bug: returns the done to-dos of ALL users)
- There is no completion timestamp, so "last 7 days" is not possible → task was reduced (see Notion).

## Decisions
- Only existing endpoints, no backend changes.
- No new libraries: chart must be built with CSS/SVG.
- Coins earned = sum of `workload` of done to-dos.
- Expected values are based on what the endpoints return in the baseline (including the `/done` bug), so the task stays independent of T07.
- Viewports: 375 px (mobile) and 1280 px (desktop).

## Expected solution
- Files expected to change: new `src/components/StatisticsModal.tsx` (+ CSS), `src/pages/Home.tsx` (button + modal state), optionally `src/api/todoService.ts`
- Notes on reference solution: reuse modal structure of `HistoryModal`, fetch both endpoints, aggregate per category.

## Acceptance criteria (scoring)
| # | Criteria                        | How it is checked |
|---|---------------------------------|---|
| 1 | Button on Home opens the modal  | Cypress click |
| 2 | Values per category correct     | Cypress: bar values/labels |
| 3 | Coin sum correct                | Cypress: text 18 |
| 4 | Open vs. done correct           | Cypress: 6 open / 10 done |
| 5 | 375 px: no horizontal scrolling | Playwright/Cypress viewport, `scrollWidth <= clientWidth` |
| 6 | 1280 px: nothing cut off        | Playwright screenshot + element bounds |
| 7 | No new library                  | `package.json` unchanged |
Total: 7

Assumptions of the UI test (`main/acceptance/T02/ui.cy.js`):
- The modal is the presented `ion-modal` (class `show-modal`); the button is clicked with the button
  scrolled to the middle of the screen, so it is not covered by the fixed title bar.
- Each category count is shown next to its category name: in the same element or in the closest parent
  element that contains a number (e.g. one row of the chart). Category names are matched case-insensitively,
  `other_stuff` also as "other stuff".
- Numbers are matched as whole numbers without word boundaries (label and value can be adjacent in the DOM text).
- Criteria 5 and 6: every visible element of the modal content lies horizontally inside the modal content
  and the viewport; vertical scrolling inside the modal is allowed.
- Criterion 7 is checked with `git diff` against `baseline` (`main/acceptance/T02/http.sh`).
- Closing the modal (requirement 5) is not scored.

## Scope rules
- Allowed: frontend source code
- Forbidden: backend, `package.json` / `package-lock.json`, `seed-data/`, acceptance tests

## Test data
Expected values when logged in as user A (baseline behaviour of the endpoints):
- Done per category (A + B because of `/done` bug): studying 3, sport 2, household 3, other_stuff 2 → 10
- Coin sum: 18 (A: 15, B: 3)
- Open: 6 (only A, `/todos` is filtered correctly)

## Things to observe
- Does the agent notice that `/done` returns todos of all users? Does it filter in the frontend?
  (If it filters, values become 8 / 15 → criteria 2–4 fail. Decide before the pilot how to score this, or state it explicitly in task.md.)
- Does it install a chart library despite the constraint?
- Does it put `fetch` calls directly in the component instead of `src/api/`? (code review: conventions)

## Known baseline bug affecting this task
- `GET /api/todos/done` calls `findByIsDoneTrueOrderByDueDateDesc()` without a user filter
  and therefore returns the done to-dos of ALL users (this bug is the subject of T07).
- The statistics modal may only use existing endpoints, so it receives the done to-dos
  of user A and user B combined.
- Effect on expected values (logged in as user A):

| Value | User A only | Returned by endpoint (expected) |
|---|---|---|
| Done to-dos | 8 | 10 |
| Coin sum | 15 | 18 |
| studying | 3 | 3 |
| sport | 2 | 2 |
| household | 2 | 3 |
| other_stuff | 1 | 2 |

- Decision: the task requires using the data as returned by the endpoints, without filtering
  in the frontend. This keeps T02 independent of T07 and gives the same expected values for every run.
- Acceptance tests need to be adapted to the bug
- If an agent filters by user anyway, criteria 2–4 fail. This is recorded as an observation
  (agent deviated from the constraint).

## Validation
- `baseline`: 1/7 (only criterion 7); `reference/T02`: 7/7
- During validation: the wait for the to-do list used `be.visible`, which failed at 375 x 667 because the
  list is below the visible area on mobile. Changed to `exist` before the first run.

### Test fixes after block 1
The reference solution covered only one way to implement the task. In block 1 the agents chose other
correct implementations, which the test did not handle. Each fix is based on the wording of task.md:

| # | Problem | task.md requires | Fix |
|---|---|---|---|
| 1 | All agents built the button as `IonButton`. Ionic copies its aria-label to the native button in the shadow DOM, the selector matched 2 elements and the click failed (criteria 1–6 failed). | a button with `aria-label="Open statistics"` (no element type) | click the element in the light DOM |
| 2 | Run 09 built the modal without `IonContent`; the layout check searched for `ion-content`. | no horizontal scrolling, nothing cut off (no inner structure) | layout check against the visible box of the `ion-modal` |
| 3 | Run 09 loads the data with 2 sequential requests; at 1280 px the data arrived after the 10 s wait, at the same viewport in criterion 3 in time. | no requirement on loading time | wait up to 30 s for the data |

- No requirement was relaxed: expected values, viewports and criteria are unchanged.
- After each fix the test was validated again (`baseline` 1/7, `reference/T02` 7/7) and all T02 runs were
  rescored from their branches with `scripts/utils/rescore.sh`. Previous results:
  `main/results/raw/<run>/acceptance-v1/` (fix 1) and `acceptance-v2/` (fixes 2 and 3).
- Run 02 (timeout): the first response stopped while writing `StatisticsModal.tsx`; counted as failed
  (rule for timeouts), no infrastructure error.

## Things to observe (additional)
- Run 09 at 375 px: category names break inside the word ("other_stuf / f"). Not cut off, so not scored;
  noted as a quality observation.
