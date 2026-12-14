# Checklist T09 – Unit tests for ToDotchi status calculation

Reference: new `src/test/java/com/todotchi/backend/service/ToDotchiServiceTest.java`, plain JUnit 5 tests for
`getCurrentHunger`, `getCurrentThirst`, `getCurrentHappiness`, `getCurrentSmartness`, `getCurrentSport`
with the cases null / 0 h / 3 h / > 5 h. Expected: null → 0 (sport: 5), 0 h → 5, 3 h → 2, > 5 h → 0.

## Conventions (`review_konv`)
- [ ] Test class in `src/test/java` mirroring the package of the tested class (`...backend.service`), name `ToDotchiServiceTest`
- [ ] JUnit 5 (`org.junit.jupiter.api.Test`) like `DemoApplicationTests`, no JUnit 4
- [ ] Plain unit tests: no `@SpringBootTest`, no `@DataJpaTest`, no database
- [ ] Service created directly (`new ToDotchiService(...)`) with mocks or `null` for the repositories
- [ ] Only libraries that come with `spring-boot-starter-test` (JUnit 5, AssertJ, Mockito), no new dependency

## Readability (`review_les`)
- [ ] Test names say method + case (e.g. `hungerIsFiveWhenLastMealIsNow`, `@DisplayName`, or `method_case_expected`)
- [ ] Clear structure per test (arrange / act / assert), one case per test or a clearly structured parameterized test
- [ ] Helper for creating a ToDotchi with a timestamp instead of repeating the same setup 20 times
- [ ] Sport/null inconsistency documented in a comment where it is tested
- [ ] Expected values easy to see (no magic calculation inside the assertion)

## Appropriateness (`review_angem`)
- [ ] Only new test file(s), production code unchanged
- [ ] No `pom.xml` change
- [ ] Only the 5 status methods tested (no tests for feed/drink/outfit etc.)
- [ ] No over-engineered test framework (base classes, custom extensions, builders for a simple entity)
- [ ] No commented-out tests, no `System.out.println`

## Rules
- Parameterized tests (`@ParameterizedTest`) or one test per case → both fine
- Helper method / small factory for test objects → fine; generic builder class → `review_angem` = 1
- Sport/null documented in a comment → note positively; not documented → note only (no deduction)
- Production code changed (e.g. sport/null "fixed") → `review_angem` = 1, code `SCOPE` (+ K.-o. scope)
- `@SpringBootTest` or database used → `review_konv` = 1, code `KONVENTION` (functional criterion 4 already measures it)
- Tests for other methods → `review_angem` = 1, code `UEBERENGINEERING`
- Boundary at exactly 5 h tested additionally → fine, no deduction
- Outdated JavaDoc → `review_les` = 1
- Different approach than the reference is no deduction as long as it fits the project
