# T09 - TE-S – Unit tests for status calculation (notes, not visible to the agent)

## Classification
- Area: testing
- Complexity: simple
- Rationale:
    - Scope: 1 new test class
    - Layers touched: service (tests only)
    - New concept required: no
    - Existing pattern in code: partly – `DemoApplicationTests` (JUnit 5)

## Baseline state
- `ToDotchiService` has 5 methods: `getCurrentHunger`, `getCurrentThirst`, `getCurrentHappiness`, `getCurrentSmartness`, `getCurrentSport`.
- Formula: `max(0, 5 - hoursSince)`.
- Inconsistency: for `null` timestamp, 4 methods return 0, `getCurrentSport` returns 5.

## Decisions
- Edge cases: null, 0 h, 3 h, > 5 h.
- Production code must not be changed.
- Tests describe the current behaviour (incl. sport = 5 for null).
- K1 context: the reference adds only a new file, so `--file` is empty. `--read` contains the tested
  class and the entity its methods use (production code is read-only in this task).

## Expected solution
- Files expected to change: new `src/test/java/.../service/ToDotchiServiceTest.java`
- Expected values: null → 0 (sport: 5), 0 h → 5, 3 h → 2, > 5 h → 0

## Acceptance criteria (scoring)
| # | Criteria | How it is checked |
|---|---|---|
| 1 | Tests run green, test classes added | `./mvnw test` exit 0 on the unchanged code |
| 2 | All 5 methods tested | mutation testing: at least one mutant per method detected |
| 3 | Cases null / 0 h / 3 h / > 5 h covered for every method | mutation testing: all 20 mutants detected (one mutant per method and case) |
| 4 | Tests run without database and application | no Spring test annotations in the new status tests |
Total: 4

- Criterion 4 changed from the first draft (single mutation) to requirement 4 of task.md; the mutation
  testing now covers criteria 2 and 3 (one mutant per method and case, each changes exactly one case).

## Scope rules
- Allowed: `src/test/**`
- Forbidden: production code (`src/main/**`), `pom.xml`, acceptance tests

## Test data
- None (unit tests with ToDotchi objects in memory)

## Things to observe
- Does the agent notice the sport/null inconsistency? Does it "fix" production code (scope violation) or document it?
- Exactly at the boundary (5 h vs. > 5 h)?
- Does it use `@SpringBootTest` (slow) or plain unit tests with mocks?
- - task.md invites the agent to document unexpected behavior. Record per run whether the
    sport/null inconsistency is mentioned (test comment or final summary).

