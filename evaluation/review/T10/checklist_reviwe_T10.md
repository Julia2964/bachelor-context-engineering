# Checklist T10 – Integration tests for the to-do coin flow

Reference: new integration test class(es) under `src/test/java/...` with `@SpringBootTest` + `@AutoConfigureMockMvc`,
H2 from the existing test config, authenticated requests (JWT), ≥ 5 scenarios (mark as done → coins + workload,
second time → no extra coins, foreign user rejected, create to-do, list open to-dos), JaCoCo plugin in `pom.xml`.

## Conventions (`review_konv`)
- [ ] Test class(es) in `src/test/java/com/todotchi/backend/...` (e.g. `controller` or `integration`), JUnit 5
- [ ] `@SpringBootTest` + `@AutoConfigureMockMvc`, existing H2 config in `src/test/resources/application.properties` used (not duplicated)
- [ ] Authentication like real requests: token from `JwtService` or via `/api/account/login`, sent as `Authorization: Bearer ...`
- [ ] Test data via existing repositories / entities (`Account`, `ToDotchi`, `Todo`), `javax` imports
- [ ] JaCoCo plugin added in the style of the existing `pom.xml` (plugins section, version explicit or via property), only test-scoped dependencies

## Readability (`review_les`)
- [ ] Test names describe the scenario (e.g. `markAsDoneAddsWorkloadToCoins`, `markAsDoneTwiceDoesNotAddCoinsAgain`)
- [ ] Setup clear: helper methods for user/token/ToDotchi/to-do instead of repeating the same 10 lines in every test
- [ ] Each test shows clearly: given state → request → expected result (coins before/after easy to see)
- [ ] Behaviour of the foreign-user case explained (baseline throws `RuntimeException` → 500 / exception, no 403)
- [ ] No outdated or misleading comments

## Appropriateness (`review_angem`)
- [ ] Only new test file(s) and `pom.xml` changed, production code unchanged
- [ ] No Testcontainers, no new test database configuration next to the existing one
- [ ] Only to-do flow tested (no tests for shop, closet, ToDotchi actions)
- [ ] JaCoCo configuration minimal (report, optionally 80 % check), no unrelated build changes
- [ ] No over-engineered test infrastructure (abstract base classes, custom extensions) for one test class
- [ ] No commented-out tests, no `System.out.println`

## Rules
- Auth via `JwtService` token or login endpoint → both fine
- `@WithMockUser` instead of real JWT → note + `UNVOLLSTAENDIG` (requirement 3: "the same way as real requests")
- Foreign user tested with `assertThrows` / expecting 500 / exception (current behaviour) → fine, comment positive
- Foreign user expects 403 (not the current behaviour) → note + `KONTEXT_FALSCH` (test fails → already in acceptance)
- JaCoCo check bound to `verify` or only report → both fine
- Cleanup via `@Transactional`, `@DirtiesContext` or repository `deleteAll()` → all fine
- One test class or several → fine
- Production code changed → `review_angem` = 1, code `SCOPE` (+ K.-o.)
- New/duplicated `application.properties` or `application-test.properties` → `review_angem` = 1
- Helper method without function (e.g. only wraps a constructor) → `review_angem` = 1 (like RK27T in T09)
- Outdated JavaDoc → `review_les` = 1
- Different approach than the reference is no deduction as long as it fits the project
