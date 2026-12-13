# Acceptance tests (main experiment)

Automated acceptance checks for the tasks T01–T10 of the main experiment.
The score of a run is the number of passed criteria; it is written to `results.csv` by `scripts/run_batch.sh`.

The infrastructure (`run_acceptance.sh`, `lib/`, `support/`, `run-cypress.js`) is taken from the pilot
(`pilot/acceptance/`). The task-specific tests in `T01/`–`T10/` were written by me based on the
acceptance criteria in `main/tasks/<task>/notes.md`.

## Structure

| Path | Content |
|---|---|
| `run_acceptance.sh` | Entry point: runs all checks of one task and writes the score |
| `lib/common.sh` | Shared helpers (login, HTTP requests, SQL, result recording) |
| `run-cypress.js` | Runs one Cypress spec and records one result per criterion |
| `cypress.config.js`, `support/e2e.js` | Cypress configuration and login command |
| `T<nn>/setup.sql` | Optional: task-specific test data, runs after `seed-data/seed.sql` |
| `T<nn>/http.sh` | Optional: HTTP, SQL and other shell-based checks |
| `T<nn>/ui.cy.js` | Optional: UI checks (Cypress) |

Each task folder contains only the files it needs.

### Criterion numbers
- Criterion numbers match the scoring tables in `main/tasks/<task>/notes.md`.
- Shell checks record a criterion with `check <nr> ...` or `record <nr> ...` (see `lib/common.sh`).
- Cypress test titles start with `C<number>`, e.g. `C2 overdue to-dos are marked`, so results can be mapped to criteria.
- Criteria without a result count as failed.

### Max. score
The max. score per task is defined in `MAX_SCORE` in `run_acceptance.sh` and must have the same value
as `MAX_SCORE` in `scripts/run_batch.sh` and the number of criteria in `notes.md`.
A task without an entry is rejected ("Unknown task"), so no task can be scored before its tests exist.

| Task | Max. score |
|---|---|
| T01 | 4 |
| T02 | 7 |
| T03 | 6 |
| T04 | 12 |
| T05 | 4 |
| T06 | 9 |
| T07 | 3 |
| T08 | 9 |
| T09 | 4 |
| T10 | 5 |

## Requirements

- `docker`, `jq`, `curl`, Node.js
- Once: `cd main/acceptance && npm install`
- For the UI checks: Firebase accounts for both seed users must exist. The passwords are stored in
  `main/acceptance/.env` (not committed), which is loaded by `run_batch.sh`:
  ```bash
  CYPRESS_USER_A_PASSWORD=...   # testuser@example.com
  CYPRESS_USER_B_PASSWORD=...   # testuser2@example.com
  ```
  When running `run_acceptance.sh` directly, export the variables first:
  ```bash
  set -a; source main/acceptance/.env; set +a
  ```

## Usage

From the repository root, with the app running (code of the branch to be tested) and
`seed-data/seed.sql` loaded on a fresh database:

```bash
main/acceptance/run_acceptance.sh T01 main/results/raw/05_T01_K1_glm-5.3-flash_r1
```

Output in the given folder:
- `acceptance.jsonl`: one line per criterion (`passed`, check type, description)
- `acceptance.json`: summary (`score`, `max_score`, passed/failed criteria, infrastructure error)
- `screenshots/`: Cypress screenshots of failed UI checks

Exit codes: `0` checks ran, `1` usage error, `2` test infrastructure error (e.g. Cypress could not start).
A low score is **not** an error: the script only reports it.

## Validation of the tests

Every test is validated twice before the first run of its task
(consequence of the pilot, where P03 criteria 5 and 6 failed for all models because of a test issue):

1. **Against `baseline`:** the new behaviour must fail. Only criteria that check existing behaviour
   (regression criteria) may pass.
2. **Against the reference solution** (branch `reference/<task>` in `to-dotchi-bachelor`, created from tag `baseline`):
   all criteria must pass.

If more criteria pass on `baseline` than expected, the test does not check what it should.
If a criterion fails on the reference solution, either the test or the reference solution is wrong.

| Task | Expected on `baseline` | Passing on `baseline` | Expected on reference |
|---|------------------------|-----------------------|-----------------------|
| T01 | 1/4                    | C3                    | 4/4                   |
| T02 | 1/7                    | C7                    | 7/7                   |
| T03 | 1/7                    | C6                    | 7/7                   |
| T04 | 1/12                   | C10                   | 12/12                 |
| T05 | 0/4                    | -                     | 4/4                   |
| T06 | 4/9                    | C6-C9                 | 9/9                   |
| T07 | 0/3                    | -                     | 3/3                   |
| T08 | 1/9                    | C9                    | 9/9                   |
| T09 | 0/4                    | -                     | 4/4                   |
| T10 | …/5                    | …                     | 5/5                   |

Results of the validation are stored in `main/results/baseline-check/<task>/` and
`main/results/reference-check/<task>/`.

### Commands

Install Cypress (once):
```bash
cd main/acceptance && npm install && cd ../..
```

Start the app on the branch to be tested (`baseline` or `reference/<task>`):
```bash
git -C to-dotchi-bachelor checkout baseline          # or: reference/T01

docker compose -f to-dotchi-bachelor/docker-compose.yml down -v
docker compose -f to-dotchi-bachelor/docker-compose.yml up --build -d
docker compose -f to-dotchi-bachelor/docker-compose.yml logs -f app
# wait for "Started DemoApplication", then Ctrl+C

docker compose -f to-dotchi-bachelor/docker-compose.yml cp seed-data/seed.sql db:/tmp/seed.sql
docker compose -f to-dotchi-bachelor/docker-compose.yml exec db psql -U postgres -d postgres -f /tmp/seed.sql
```

Run the checks:
```bash
set -a; source main/acceptance/.env; set +a

main/acceptance/run_acceptance.sh T01 main/results/baseline-check/T01     # on baseline
main/acceptance/run_acceptance.sh T01 main/results/reference-check/T01    # on reference/T01
```

Afterwards switch To-Dotchi back to `main`:
```bash
docker compose -f to-dotchi-bachelor/docker-compose.yml down -v
git -C to-dotchi-bachelor checkout main
```

## Adding the tests of a task

1. Write the tests in `main/acceptance/T<nn>/` (`setup.sql`, `http.sh`, `ui.cy.js` as needed).
2. Add the task to `MAX_SCORE` in `run_acceptance.sh`.
3. Add the task to `CHECKS` and `MAX_SCORE` in `scripts/run_batch.sh`.
4. Validate against `baseline` and `reference/<task>` and fill in the table above.
5. Commit the tests before the first run of the task. Validated tests are not changed afterwards.
