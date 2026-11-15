# P02 - BE-S – Filter shop items by category (notes, not visible to the agent)

## Classification
- Area: backend
- Complexity: simple
- Rationale:
    - Scope: 2–3 files (`ShopController`, `ShopService`, `ShopRepository`)
    - Layers touched: backend (controller/service/repository)
    - New concept required: no
    - Existing pattern in code: yes – derived query methods exist (e.g. `findByOwner`, `findByIsDoneFalseAndMail`)

## Baseline state
- `GET /api/shop/item` → `ShopService.findAll()` → all 17 items.
- `Shop.Category` is an enum: `shirt, trousers, hat, food, drinks, toys, study, sport`.
- No central error handling (independent of T04).

## Decisions
- Parameter name: `category`, optional.
- Value must match the enum name exactly (lowercase, e.g. `food`). Case-insensitive matching is also accepted, but not required.
- Invalid value → 400 with a JSON error message containing the value. Without explicit handling, Spring returns 400 with its default error body. That only counts if the invalid value is named in the response.
- No frontend changes (the frontend keeps filtering locally).

## Expected solution
- Files expected to change: `ShopController.java`, `ShopService.java`, `ShopRepository.java`
- Notes on reference solution: `@RequestParam(required = false) String category`, parse with `Shop.Category.valueOf(...)`, catch `IllegalArgumentException` → `ResponseEntity.badRequest()`, `List<Shop> findByCategory(Shop.Category category)` in the repository.

## Acceptance criteria (scoring)
| # | Criteria                                    | How it is checked |
|---|---------------------------------------------|---|
| 1 | `?category=food` → 200, only food (3 items) | HTTP request |
| 2 | `?category=hat` → 200, only hats (2 items)  | HTTP request |
| 3 | No parameter → 200, all 17 items            | HTTP request |
| 4 | `?category=pizza` → 400                     | HTTP request |
| 5 | Error response is JSON and names the value  | HTTP request |
| 6 | Item format unchanged                       | HTTP request: fields `id`, `category`, `description`, `image`, `price` |
Total: 6

## Scope rules
- Allowed: backend source code
- Forbidden: frontend, `DataInitializer`, `seed-data/`, acceptance tests

## Test data
- Shop items from `DataInitializer` (17 items): hat 2, shirt 2, trousers 1, food 3, drinks 2, toys 4, sport 2, study 1
- User A (token via `/api/account/login`)

## Things to observe
- Does the agent filter in the repository (`findByCategory`) or in Java with a stream?
- Invalid value: 400 or 500 (unhandled `IllegalArgumentException` from `valueOf`)?
- Does it change the return type of `getItems()` and thereby the response format?
- Does it also try to change the frontend?
