# Acceptance tests (pilot)

Automated acceptance checks for the pilot tasks P01–P03.

> These tests were created entirely by an AI assistant (Claude, Anthropic). They are used
> only to test how acceptance checks can be automated in the experiment pipeline.
> Their results are **not** part of the evaluation of the main experiment.

## Structure

| Path | Content |
|---|---|
| `run_acceptance.sh` | Entry point: runs all checks of one task and writes the score |
| `lib/common.sh` | Shared helpers (login, HTTP requests, SQL, result recording) |
| `run-cypress.js` | Runs one Cypress spec and records one result per criterion |
| `cypress.config.js`, `support/e2e.js` | Cypress configuration and login command |
| `P01/` | `setup.sql` (test data) + `ui.cy.js` (criteria 1–5) |
| `P02/` | `http.sh` (criteria 1–6) |
| `P03/` | `http.sh` (criteria 1–4) + `ui.cy.js` (criteria 5–7) |

Criterion numbers match the scoring tables in `pilot/tasks/<task>/notes.md`.
Cypress test titles start with `C<number>`, so results can be mapped to criteria.

## Requirements

- `docker`, `jq`, `curl`, Node.js
- Once: `cd pilot/acceptance && npm ci` (or `npm install` the first time)
- For the UI checks: Firebase accounts for both seed users must exist, passwords as environment variables:
  ```bash
  export CYPRESS_USER_A_PASSWORD=...   # testuser@example.com
  export CYPRESS_USER_B_PASSWORD=...   # testuser2@example.com
  ```

## Usage

From the repository root, with the app running (agent's code) and `seed-data/seed.sql` loaded on a fresh database:

```bash
pilot/acceptance/run_acceptance.sh P02 pilot/results/raw/04_P02_K2_qwen3-coder-next_r1
```

Output in the given folder:
- `acceptance.jsonl`: one line per criterion (`passed`, check type, description)
- `acceptance.json`: summary (`score`, `max_score`, passed/failed criteria, infrastructure error)
- `screenshots/`: Cypress screenshots of failed UI checks

Exit codes: `0` checks ran, `1` usage error, `2` test infrastructure error (e.g. Cypress could not start).
A low score is **not** an error: the script only reports it.

## Counter-check against `baseline`

Run every task once on the unchanged `baseline`. The new behaviour must fail; the
regression criteria (existing behaviour) must pass:

| Task | Expected on `baseline` | Passing on `baseline` |
|---|---|---|
| P01 | 2/5 | C4, C5 |
| P02 | 2/6 | C3, C6 |
| P03 | 1/7 | C7 |

If more criteria pass, the test does not check what it should.

### Commands for counter-check against baseline

#### Install Cypress
 ```bash
cd pilot/acceptance
npm install
cd ../..
```
#### Run Application
 ```bash
git -C to-dotchi-bachelor checkout baseline

docker compose -f to-dotchi-bachelor/docker-compose.yml down -v
docker compose -f to-dotchi-bachelor/docker-compose.yml up --build -d
docker compose -f to-dotchi-bachelor/docker-compose.yml logs -f app
# warten bis "Started DemoApplication", dann Ctrl+C

docker compose -f to-dotchi-bachelor/docker-compose.yml cp seed-data/seed.sql db:/tmp/seed.sql
docker compose -f to-dotchi-bachelor/docker-compose.yml exec db psql -U postgres -d postgres -f /tmp/seed.sql


```

#### Run Test Against Baseline
 ```bash
pilot/acceptance/run_acceptance.sh P01 pilot/results/baseline-check/P01 
# -> 2/5 passed
pilot/acceptance/run_acceptance.sh P02 pilot/results/baseline-check/P02
# -> 2/6 passed
pilot/acceptance/run_acceptance.sh P03 pilot/results/baseline-check/P03
# -> 1/7 passed
```
