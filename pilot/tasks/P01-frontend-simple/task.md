# P01 FE-S: Disable unaffordable shop items

### Goal

Users should immediately see which shop items they cannot afford.

### Current situation

Every item in the shop has an active "Buy" button, even if the user does not have enough coins. Users only find out after clicking that the purchase fails.

### Requirements

1. If an item's price is higher than the user's current coins, its "Buy" button is disabled.
2. Unaffordable items are visually greyed out and have the CSS class 'unaffordable'.
3. Unaffordable items show the label "Not enough coins".
4. Items the user can afford are displayed and behave as before.
5. Clothing that has already been bought still shows "Already bought" and stays disabled.

### Constraints

- Only change what is necessary for this task. No unrelated refactoring.
- Do not add new dependencies unless the task explicitly allows it.
- Existing API paths and request/response formats stay unchanged unless the task requires otherwise.
- Do not ask questions. If something is unclear, make a reasonable assumption and state it at the end.
- Do not make any changes to the backend.
- Use the coin value that is already available in the frontend. Do not add a new API request.

### Done when

- `npm run build` runs without errors and `npm run lint` reports no errors.
- Only items with a price higher than the user's coins are disabled and marked as unaffordable.