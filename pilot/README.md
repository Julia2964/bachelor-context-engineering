# Preliminary study (pilot)

The preliminary study validates the experiment pipeline and is used to select the model
for the main experiment. Decisions that apply to all runs are documented in
[`docs/experiment-decisions.md`](../docs/experiment-decisions.md).

## Structure

| Path | Content                                                                  |
|---|--------------------------------------------------------------------------|
| `tasks/` | Pilot tasks P01–P03 (`task.md` for the agent, `notes.md` for evaluation) |
| `run-order.csv` | Order of all 18 runs (randomized)                                        |
| `results/results.csv` | One row per run with all metrics                                         |
| `results/raw/<run>/` | Raw data per run (diff, commits, Aider logs, test output)                |
| `acceptance/` | Automated acceptance tests for P01–P03 (see `acceptance/README.md`) |

## Pilot tasks

The pilot tasks P01–P03 (`task.md` and `notes.md`) and their acceptance tests (`acceptance/`) were created entirely by an AI assistant
(Claude, Anthropic) based on the existing task format of the main experiment and the
To-Dotchi code base. They were reviewed for overlap with the main tasks T01–T10, but not
written by me.

This is acceptable because the pilot tasks are used for testing purposes only: they validate
the experiment pipeline and support the model selection. Results of the pilot are **not**
part of the evaluation of the main experiment.

## Run order (`run-order.csv`)

Each row is one run. The batch script processes the rows from top to bottom.

| Column | Example | Meaning |
|---|---|---|
| `run_id` | `01` | Unique ID of the run, also defines the order |
| `task` | `P02` | Task to be solved (P01, P02, P03) |
| `context` | `K2` | Context level (always K2 in the pilot) |
| `model` | `glm-5.3-flash` | Model used by Aider |
| `repetition` | `1` | Repetition of this task/model combination (1 or 2) |
| `block` | `1` | Block the run belongs to; a block can be started as one batch |
| `branch` | `pilot/P02/K2/glm-5.3-flash/r1` | Git branch in `to-dotchi-bachelor` the agent works on |

### How the order was created
- Block 1 (runs 01–09) contains every task/model combination once (repetition 1),
  block 2 (runs 10–18) contains them again (repetition 2).
- Within each block the order is randomised, so that temporary slowdowns or outages
  of the API do not affect only one model.
- The randomisation uses a fixed seed (42), so the order can be reproduced.
- `repetition` and `block` are identical in the pilot. They are separate columns because
  blocks in the main experiment may be split differently.

### How the scripts use it
- `run_batch.sh --block 1` runs only the rows of block 1.
- `task`, `context` and `model` define the Aider call.
- Each run starts on a new branch named after `branch`, created from tag `baseline`.
- Runs whose `run_id` already appears in `results/results.csv` are skipped when resuming.

## Results
_To be completed after the pilot: model selection, problems, changes for the main experiment._

### Findings so far
- Acceptance tests counter-checked against `baseline`: P01 2/5, P02 2/6, P03 1/7, as expected.
- Scripts run in Git Bash on Windows; jq.exe needs Windows paths and outputs `\r` (handled in the scripts).
- UI checks need Firebase accounts with passwords for both seed users; passwords are kept in `pilot/acceptance/.env` (not committed).
- The backend resets coins and timestamps of `testuser@example.com` on every login
  (`AccountService.loginOrCreate`). Tasks that check coins or ToDotchi stats must use user B or account for this.
- Run 06 was executed first, separately, as a test of the frontend path (npm, Cypress); the remaining runs of block 1 follow in the defined order.

- Block 1: deepseek-v4-flash entered repetition loops in runs 05 and 07 (timeout after 30 min).
- Run 03 (qwen, P03): edit format errors (4 SEARCH/REPLACE blocks failed), compile error; read-only file types.ts was edited.
- Input tokens are identical for all models per task: Aider counts them with one uniform tokenizer (approximation).
- Baseline already passes some criteria (P02: 2/6, P03: 1/7); main metric: task fully solved (score = max).
- Changes before block 2: timeout 15 min, score 0 if the app does not start, detection of edited read-only files, notes column filled automatically, CSV bug for empty files fixed.
- Run 17 (qwen, P01 r2) failed because of a Docker BuildKit cache error ("failed to prepare extraction snapshot"), not because of the model, but was scored 0/5. Fix: `run_batch.sh` now retries `docker compose up` once if no build step of the code failed, otherwise marks the run as `infra_error=1` (score NA). 
Run 17 was repeated on 2026-11-19; raw data of the failed attempt kept in `raw/17_..._infra-error`.

### Changes for the main experiment
- Move main tasks into `main/` (same structure as `pilot/`).
- `run_batch.sh`: add T01–T10 to `CHECKS`, add context levels K1 and K3.
- `run_acceptance.sh`: add T01–T10 to `MAX_SCORE`.
