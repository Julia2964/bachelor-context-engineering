# Baseline

| Item | Value            |
|---|------------------|
| Git tag | baseline         |
| Commit | a9edeeb          |
| JDK | Corretto 17.0.21 |
| Node | v22.11.0         |

## Static analysis

| Tool | Errors | Warnings |
|---|---|---|
| ESLint (frontend) | 0 | 4 |
| PMD / Checkstyle (backend) | – | – |

## Tests

| Suite | Result |
|---|---|
| Backend (`./mvnw test`) | 2 passed |
| Frontend unit (`npm run test.unit -- --run`) | … |
| Frontend e2e (`npx cypress run`) | 1 passed |
