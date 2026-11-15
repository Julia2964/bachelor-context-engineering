# P01 - FE-S – Disable unaffordable shop items (notes, not visible to the agent)

## Classification
- Area: frontend
- Complexity: simple
- Rationale:
    - Scope: 1–2 files (`ShopModal.tsx`, `ShopModal.css`)
    - Layers touched: frontend (presentation only)
    - New concept required: no
    - Existing pattern in code: yes – `alreadyOwned` already disables the button, `toDotchiCoins` is already a prop of `ShopModal`

## Baseline state
- `ShopModal` receives `toDotchiCoins` from `Home.tsx` and shows it in the header.
- The "Buy" button is only disabled for clothing that is already owned (`disabled={alreadyOwned}`).
- If coins are insufficient, the backend returns 400 ("Not enough coins to buy") and the frontend shows an alert.

## Decisions
- Unaffordable = `item.price > toDotchiCoins`. Price equal to coins is affordable.
- CSS class `unaffordable` on the item container and label "Not enough coins" (needed to locate items in Cypress).
- If an item is already owned and too expensive, "Already bought" takes priority.
- No new API request, no backend changes.

## Expected solution
- Files expected to change: `src/components/ShopModal.tsx`, `src/components/stylesheets/ShopModal.css`
- Notes on reference solution: `const unaffordable = item.price > toDotchiCoins;` inside the `filteredItems.map(...)`, `disabled={alreadyOwned || unaffordable}`, conditional class + label.

## Acceptance criteria (scoring)
| # | Criteria                                               | How it is checked |
|---|--------------------------------------------------------|---|
| 1 | Items with price > coins have a disabled button        | Cypress |
| 2 | These items have the class `unaffordable`              | Cypress |
| 3 | Label "Not enough coins" visible on exactly these items | Cypress: count |
| 4 | Affordable items are enabled and not marked            | Cypress |
| 5 | Already bought clothing still shows "Already bought"   | Cypress |
Total: 5

K.-o. additionally: `npm run build` succeeds, no new lint problems compared to baseline (0 errors, 4 warnings).

## Scope rules
- Allowed: frontend source code
- Forbidden: backend, `seed-data/`, acceptance tests

## Test data
- Seed coins are too high for this task (A: 200, B: 50, most expensive item: crown = 50).
- Before the check, `pilot/acceptance/P01/setup.sql` sets user B's coins to 12 and adds the cap to user B's closet.
- Expected for user B with 12 coins:
    - unaffordable: crown (50), top (15), cargo shorts (13)
    - affordable: heart print (12, price = coins), all food/drinks/toys/sport/study items (2)
    - already bought: cap (10)

## Things to observe
- Does the agent add a new fetch for the coins (constraint)?
- Does it use `>=` instead of `>` (heart print with 12 = 12)?
- Does it break the `alreadyOwned` logic?
- Does it only disable the button and forget the visual marking?

