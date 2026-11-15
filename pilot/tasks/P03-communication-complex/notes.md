# P03 - CO-C – Rename the ToDotchi (notes, not visible to the agent)

## Classification
- Area: communication (frontend ↔ backend ↔ database)
- Complexity: complex
- Rationale:
    - Scope: 6–7 files
    - Layers touched: frontend, backend, persistence
    - New concept required: yes – new endpoint with validation, edit mode in the UI, state sync after saving
    - Existing pattern in code: partly – `PUT /api/todotchi/{id}/outfit`, `toDotchiService.ts`, `name` already in `ToDotchiDto` and `types.ts`

## Baseline state
- `ToDotchi.name` exists in the entity, the DTO and `GET /api/todotchi/{accountId}`.
- The name is rendered in `Home.tsx` (`<div className="todotchi-name">{toDotchi?.name ?? 'test'}</div>`). There is no way to change it.
- The frontend sends the `accountId` as `{id}`. With the seed data, account ID = ToDotchi ID (A = 1, B = 2).
- No ownership check in `ToDotchiService.getById` (that is part of T04, not of this task).

## Decisions
- Body: `{ "name": "..." }`, response: updated `ToDotchiDto`.
- Validation in the backend: trim, 1–20 characters, otherwise 400 with JSON.
- Buttons are identified via `aria-label="Rename ToDotchi"` and `aria-label="Save name"`.
  Reason: acceptance tests must be able to locate the buttons in every run.
- No ownership check required. Reason: avoid overlap with T04. If the agent adds one anyway, it is not penalised.
- All decisions above are stated in task.md (except the ownership decision).

## Expected solution
- Files expected to change: `ToDotchiController`, `ToDotchiService`, possibly a small DTO for the body, `src/api/toDotchiService.ts`, `Home.tsx` (or a new small component), `pages/stylesheets/Home.css`
- Notes on reference solution: `@PutMapping("/{id}/name")` analogous to `updateOutfit`, `IllegalArgumentException` → 400, `updateToDotchiName(name)` in the frontend with `accountId` from localStorage, edit mode next to `.todotchi-name` in `Home.tsx`, then `setToDotchi(updated)`.

## Acceptance criteria (scoring)
| # | Criteria                                            | How it is checked |
|---|-----------------------------------------------------|---|
| 1 | PUT valid name → 200 and DB changed                 | HTTP + SQL |
| 2 | Name is trimmed (`"  Fox  "` → `"Fox"`)             | HTTP + SQL |
| 3 | Empty name / only spaces → 400, DB unchanged        | HTTP + SQL |
| 4 | Name with 21 characters → 400, DB unchanged         | HTTP + SQL |
| 5 | UI: rename visible without reload                   | Cypress via `[aria-label="Rename ToDotchi"]` / `[aria-label="Save name"]` |
| 6 | UI: invalid name → error message, old name visible  | Cypress |
| 7 | Rest of the home screen still works (shop opens)    | Cypress |
Total: 7

## Scope rules
- Allowed: backend and frontend source code
- Forbidden: database schema, `DataInitializer`, `seed-data/`, acceptance tests

## Test data
- User A, ToDotchi "Dotchi" (id 1)
- Names: `"Fox"`, `"  Fox  "`, `""`, `"   "`, 20 characters (valid), 21 characters (invalid)

## Things to observe
- Does the agent implement both sides, or only backend / only frontend (typical for low context)?
- Is `Home.tsx` adapted, or is the name only visible after a reload?
- Validation only in the frontend instead of the backend?
- Does it use the `accountId` like the other service functions or invent a new way to get the ID?
- Are the aria-labels used exactly as specified?