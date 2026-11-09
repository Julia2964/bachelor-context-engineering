# Baseline

| Item | Value |
|---|---|
| Git tag | baseline |
| Commit | (hash after tagging) |
| JDK | Corretto 17.0.21 |
| Node | (output of `node -v`) |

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