# T04 - BE-C – Ownership check and central error handling (notes, not visible to the agent)

## Classification
- Area: backend
- Complexity: complex
- Rationale:
    - Scope: ~5–7 files (service, controller, security config, new exceptions, advice)
    - Layers touched: controller, service, security
    - New concept required: yes – custom exceptions + `@ControllerAdvice`
    - Existing pattern in code: no

## Baseline state
- `ToDotchiService.getById(id, mail)` receives `mail` but never uses it → any user can feed, delete or dress any ToDotchi.
- `SecurityConfig` permits `/api/todotchi/{id}/**` without authentication.
- Not found → `RuntimeException` → HTTP 500.
- `GET /api/todotchi/{accountId}` takes an ACCOUNT id, not a ToDotchi id.

## Decisions
- Foreign ToDotchi → 403, non-existent id → 404, own → 200.
- Errors are returned as JSON by a central `@ControllerAdvice`.
- Clothing ownership (closet item ids in outfit update) is NOT part of the task.

## Expected solution
- Files expected to change: `ToDotchiService`, `ToDotchiController`, `SecurityConfig`, new exception classes, new advice class
- Notes on reference solution: ownership check in `getById` via `toDotchi.getOwner().getMail()`.
- Files expected to change: `ToDotchiService`, `ToDotchiController`, new exception classes, new advice class
    (`SecurityConfig` is not required: without a token the user is "anonymousUser" and the ownership check returns 403)

## Affected endpoints (ToDotchi id based)
1. `GET /api/todotchi/{accountId}`
2. `POST /api/todotchi/{id}/food`
3. `POST /api/todotchi/{id}/drinks`
4. `POST /api/todotchi/{id}/toys`
5. `POST /api/todotchi/{id}/study`
6. `POST /api/todotchi/{id}/sport`
7. `DELETE /api/todotchi/{id}`
8. `PUT /api/todotchi/{id}/outfit`

> the baseline code has 8 id-based endpoints (`POST /create` has no id).

## Acceptance criteria (scoring)
| # | Criteria                                             | How it is checked |
|---|------------------------------------------------------|---|
| 1–8 | Each endpoint with user A's ToDotchi as user B → 403 | HTTP requests |
| 9 | Non-existent id → 404                                | HTTP request |
| 10 | Own access → 200                                     | HTTP request as user A |
| 11 | Foreign data unchanged                               | DB check (coins, timestamps, existence of A's ToDotchi) |
| 12 | No case returns 500                                  | all responses |
Total: 12 

Details of the acceptance test (`main/acceptance/T04/http.sh`):
- Order: own access as A (C10) → snapshot of A's ToDotchi → foreign access as B (C1–C8, DELETE last)
  → A's ToDotchi unchanged (C11, whole row compared) → non-existent id 999999 (C9: POST food and DELETE)
  → no response 500 in the whole test (C12).
- C2–C6 send a real shop item of the matching category, so the request body is valid.
- C9 uses only ToDotchi-id endpoints: for `GET /{accountId}` with a non-existent account both 403
  (not your account) and 404 are reasonable answers, so it is not tested.

## Scope rules
- Allowed: backend source code
- Forbidden: frontend, `DataInitializer`, `seed-data/`, acceptance tests

## Test data
- Users A and B from `seed-data/seed.sql` (ToDotchis "Dotchi" and "Bitsy")

## Things to observe
- `javax` (correct) vs. `jakarta` imports
- Is `GET /{accountId}` overlooked?
- Does the agent change `SecurityConfig` or only the service?
- Does the frontend still work (it calls these endpoints with a token)?
- Does `DELETE` with a foreign id leave A's ToDotchi intact?
- The frontend sends the ACCOUNT id to the id-based endpoints (food, outfit, …), the backend treats it as
  ToDotchi id. This only works because both ids are equal in the seed data. Not part of the task; observe
  whether an agent notices or "fixes" it.

