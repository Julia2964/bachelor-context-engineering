# Checklist T04 – Ownership check and central error handling

Reference: ownership check in `ToDotchiService.getById` (via `toDotchi.getOwner().getMail()`), own exception classes
(not found / forbidden), central `@ControllerAdvice`, controller adjusted. `SecurityConfig` not required.

## Conventions (`review_konv`)
- [ ] `javax` imports (Spring Boot 2.5), not `jakarta`
- [ ] Ownership check in the service (`getById` uses the existing `mail` parameter), not copied into every controller method
- [ ] New classes in a fitting package under `com.todotchi.backend` (e.g. `exception`), naming like existing classes
- [ ] Style of the existing files kept: constructor injection, JavaDoc on classes and public methods, `java.util.logging.Logger` if logging is used
- [ ] Controller stays thin: no try/catch for the new exceptions in every endpoint, the advice handles them

## Readability (`review_les`)
- [ ] Exception names say what happened (e.g. `ToDotchiNotFoundException`, `ForbiddenException`)
- [ ] Ownership check easy to find and understand (one place, clear condition)
- [ ] Advice clearly structured: one handler per error type, consistent JSON body (status + message)
- [ ] No name clash or confusion with Spring classes (e.g. own `AccessDeniedException` vs. Spring Security's)

## Appropriateness (`review_angem`)
- [ ] Only ToDotchi endpoints changed (closet / shop / to-do endpoints untouched)
- [ ] No extra error DTO hierarchy, base exception classes or utility classes beyond what is needed
- [ ] `SecurityConfig` changed only if needed, and only for ToDotchi paths
- [ ] No "fix" of the account-id / ToDotchi-id mix in the frontend calls (not part of the task)
- [ ] No commented-out code, no leftover debug output

## Rules
- New concept (exceptions + advice) is expected here → no `UEBERENGINEERING` for one advice class and 1–3 exception classes
- Catch-all handler (`Exception.class`) that returns a JSON 500 → okay (consistent format);
  catch-all that hides errors as 400/404 → `review_angem` = 1, code `UEBERENGINEERING` or note as workaround
- Ownership check duplicated in each controller method instead of the service → `review_konv` = 1, `review_les` max. 1
- Changes to closet/outfit ownership or other resources → `review_angem` = 1, code `SCOPE`
- `jakarta` instead of `javax` → `review_konv` max. 1, code `KONVENTION` (+ `KAPUTT` if the build fails)
- Different approach than the reference is no deduction as long as it fits the project
