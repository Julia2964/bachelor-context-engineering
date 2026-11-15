# P02 BE-S: Filter shop items by category

### Goal

The backend should be able to return only the shop items of one category.

### Current situation

The endpoint for shop items always returns all items. There is no way to request only the items of a specific category.

### Requirements

1. `GET /api/shop/item` accepts an optional query parameter `category`, e.g. `GET /api/shop/item?category=food`.
2. If `category` is set, only items of this category are returned.
3. If `category` is not set, all items are returned as before.
4. If `category` is not a valid shop category, the backend responds with HTTP 400 and a JSON error response that names the invalid value.
5. The response format of the items stays unchanged.

### Constraints

- Only change what is necessary for this task. No unrelated refactoring.
- Do not add new dependencies unless the task explicitly allows it.
- Existing API paths and request/response formats stay unchanged unless the task requires otherwise.
- Do not ask questions. If something is unclear, make a reasonable assumption and state it at the end.
- Do not make any changes to the frontend.

### Done when

- `./mvnw test` runs without errors and the application builds.
- A valid category returns only items of this category, no category returns all items, and an invalid category returns HTTP 400.