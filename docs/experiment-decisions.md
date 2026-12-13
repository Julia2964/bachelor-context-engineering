# Experiment decisions

Decisions that apply to both the pilottest and the main experiment.

## Metrics

### Iteration
One iteration = one response of the LLM to a request from Aider within a run.
This includes Aider's automatic correction rounds (e.g. after lint or test errors).
Calls for generating commit messages are **not** counted.

Source: Aider LLM history log of the run.

### Tokens
- Measured: input tokens (sent) and output tokens (received) of all LLM calls for the task.
- Tokens for Aider's automatic commit messages are logged **separately** and are not part of the token usage of the task.
- Source: Aider LLM history log / Aider console output ("Tokens: … sent, … received").
- Source: Aider analytics log (`--analytics-log`, local file only), sum of `prompt_tokens` / `completion_tokens` over all `message_send` events. Commit message calls are not included in these events.
- Input tokens are counted by Aider with a uniform tokenizer (identical counts for all models with the same context); they are an approximation, but comparable across models and context levels.

### Duration
Wall-clock time of the agent run (start of Aider until Aider exits). Build, checks and acceptance tests are logged separately.

## Agent configuration

| Setting | Value                      | Reason |
|---|----------------------------|---|
| Agent | Aider (version:0.86.2)     | fixed for all runs |
| Model | `glm-5.3-flash` via SAIA (GWDG/KISSKI) | selected in the pilot, see "Preliminary study" |
| Edit format | `diff`                     | same for all models; edit-format errors are part of the comparison |
| Repo map | disabled (`map-tokens: 0`) | context is controlled only via the context levels |
| Auto commits | enabled                    | every agent step is traceable as a commit |
| Weak model | same as main model         | no other model involved in a run |
| Confirmations | `yes-always`               | runs without human interaction |
| Config file | `config/.aider.conf.yml` | all settings in one place |
| Lint / test by Aider | built-in syntax check only (`auto-lint`), no `lint-cmd` / `test-cmd`, `auto-test: false` | the result should reflect what the model achieves with the given context, without feedback from project checks; build, lint and tests are run after the agent run |
| Shell commands | disabled | agent must not change the environment |

## Context levels

The context levels are cumulative: each level contains everything from the level below.

| Level | Content | Passed to Aider as |
|---|---|---|
| K1 | Task-relevant files | `--file` (editable) and `--read` (read-only) |
| K2 | K1 + project structure document `shared-context/project-structure.md` | additionally `--read` |
| K3 | K2 + full content of the repository | K1 files as before; structure document and all files of shared-context/k3-files.txt not already in K1 additionally as --read |

The pilot uses K2 only.

### Selection of task-relevant files (K1)

- **Editable files (`--file`):** the files expected to change, as listed under
  "Expected solution" in the task's `notes.md`.
- **Read-only files (`--read`):** types and classes that are used directly at the
  code locations to be changed (e.g. DTOs, entities, enums, repository interfaces,
  frontend type definitions). Only one level of dependencies is included; other
  imports of the changed files are not added.
- New files that a solution may create are not part of the context; the agent has to create them itself.
- The file list of each task is stored in `<task folder>/context-K1.txt` and stays the same for all runs of that task. It is used for all context levels; K2/K3 are added by the script.

Main experiment: the editable files are the files changed by the reference solution of the task
(`git diff --name-only --diff-filter=M baseline..reference/<task>`, i.e. without new files);
the read-only files follow the same rule as above.v

### Project structure document (K2)

`shared-context/project-structure.md` describes the tech stack, the file tree,
the architecture and data flow, the data model and the API endpoints.
It is the same for all tasks and is not changed after it was committed
(commit: e6d76c40b60a999ae8fa865729065288d4bff1ab).
- The file tree in the structure document contains all source, test, build and run configuration files; project metadata, editor/platform configuration and static placeholder files are omitted.
- Size: 3,109 tokens (approximation via Aider `/tokens`, default tokenizer; actual token counts per model are taken from the run logs).

### Entire repository (K3)
- K3 contains the full content of all files listed in the file tree of the structure document
  (same selection rule: source, test, build and run configuration files).
- Excluded: binary files (images, PDF, JAR), `package-lock.json` (generated, ~120k tokens),
  Maven wrapper scripts, project metadata and editor/platform configuration.
- File list: `shared-context/k3-files.txt` (82 files, generated from tag `baseline`, commit: dad58257b859a20eadddb993a81ed005a4cfe09e).
- Size: … tokens (Aider `/tokens`).

### Excluded from the context

- `notes.md` of a task is never part of the context, because it contains the expected solution
  and the acceptance criteria.
- Acceptance tests, seed data and result files are never part of the context.
- Aider's repo map is disabled (`map-tokens: 0`), so the agent receives no context
  beyond the defined level.
- `shared-context/raw/` contains the raw data used to write the structure document and is never part of the context.

## Runs

- Each run starts on a new branch from tag `baseline` in `to-dotchi-bachelor`.
- Branch name: `<study>/<task>/<context>/<model>/r<repetition>`, e.g. `pilot/P01/K2/qwen3-coder-next/r1`
- Run order is randomised within blocks (one block = one repetition), seed 42. See `pilot/run-order.csv`.
- Results per run: `<study>/results/raw/<run_id>_<task>_<context>_<model>_r<repetition>/`
- Timeout per agent run: 15 min. Runs that exceed it are stopped and counted as failed (note in `results.csv`).
- Runs in which the environment fails (e.g. `docker compose up` fails) are marked `infra_error=1`, not scored, and repeated with `--run <id>`.
- The agent configuration (Aider settings, model, context levels, task texts) is frozen before the first run
  of the main experiment and is not changed between blocks.
- Reference solutions, acceptance tests and task-specific pipeline steps are added per task area before the
  first run of that area (see "Reference solutions and acceptance tests"). Once the tests of a task have
  been validated, they are not changed. Changes to shared scripts must not change the results of task areas
  that have already been run.
- Branch prefix: `pilot` for the pilot, `main-exp` for the main experiment
    (a prefix `main/` is not possible, because the branch `main` exists in `to-dotchi-bachelor`).
- If the app exits because the database was not ready yet ("Connection to db:5432 refused"), the app is
  restarted once (added before block 3; did not occur in blocks 1 and 2). Other start errors
  (e.g. compile errors) still count as "app did not start" (score 0).
- Infrastructure errors: a run is repeated with `--run <id>` if no model response arrived at all
    (provider error, empty response, no response within the time limit) or if the environment failed
    (Docker). Runs in which the model answered and then hit the time limit count as timeout (failed).
- Runs interrupted by the test machine (sleep, shutdown) are repeated.
- Raw data of first attempts is kept in `main/results/raw/_repeated/`; every repeated or rescored run
  is listed in `main/results/repeated-runs.md`.
- T09 K1 has no `--file` entries (the reference only adds a new file). The batch skipped all T09 runs of
  block 9 (77–80) because of a check for `--file` entries. The check was changed to skip only context
  files without any entries; the agent configuration is unchanged. Runs 77–80 were run afterwards
  (first execution, not repeated runs).

## Reference solutions and acceptance tests

### Reference solutions
- One reference solution per task, as branch `reference/<task>` in `to-dotchi-bachelor`, created from tag `baseline`.
- Purpose: (1) show that the task can be solved and the acceptance tests can be passed,
  (2) define the K1 file list of the task. The reference solutions are not part of the evaluation
  and are not compared with the agent runs.
- They are kept minimal: only the changes required by `task.md`, no refactoring.
- The reference solutions were created with the help of an AI assistant (Claude, Anthropic).
  I reviewed every solution, kept it minimal and validated it against the acceptance tests.

### Acceptance tests
- Location: `main/acceptance/<task>/` (`setup.sql`, `http.sh`, `ui.cy.js` as needed), infrastructure taken
  from the pilot. Details: `main/acceptance/README.md`.
- Criteria and their numbers are defined in the scoring table of `main/tasks/<task>/notes.md`;
  assumptions of the tests are documented there as well.
- Score of a run = number of passed criteria. Criteria without a result count as failed.
- Task-specific test data is added by `setup.sql` after `seed-data/seed.sql`.
- UI tests run in a browser with time zone Europe/Berlin.

### Validation
Consequence of the pilot (P03 criteria 5 and 6 failed for all models because of a test issue):
every test is validated before the first run of its task.
1. Against `baseline`: the new behaviour must fail; only criteria that check existing behaviour may pass.
2. Against `reference/<task>`: all criteria must pass.

Results: `main/results/baseline-check/<task>/` and `main/results/reference-check/<task>/`,
summary in `main/acceptance/README.md`.

- Exception: if a test turns out to score correct solutions as failed after runs have been made,
  the test is fixed, validated again (baseline, reference solution and an affected run) and all runs of
  that task are rescored from their branches. The agent runs themselves are not repeated, because the
  agent never sees the tests. Previous results are kept (`acceptance-v1/`). Happened once: T02 in block 1.
- Exception: if a test turns out to score correct solutions as failed after runs have been made, it is fixed
  under these rules:
  1. The fix must follow from the wording of task.md; requirements are not relaxed
     (no change of expected values, viewports or criteria).
  2. The fixed test is validated again against `baseline` (must still fail) and the reference solution.
  3. All runs of the task are rescored from their branches (`scripts/utils/rescore.sh`);
     the agent runs are not repeated, because the agent never sees the tests.
  4. Previous results are kept (`acceptance-v<n>/`), the fix is documented in the task's `notes.md`.
- This happened for T02 after block 1 (3 fixes, see `main/tasks/T02-frontend-complex/notes.md`).

## Preliminary study (pilot)

- 3 tasks (P01 FE-S, P02 BE-S, P03 CO-C) × 3 models × 2 repetitions = 18 runs
- Context level fixed at K2
- Models: glm-5.3-flash, qwen3-coder-next, deepseek-v4-flash-0731
- Goal: validate the experiment pipeline and select the model for the main experiment


### Result: model selection

**Selected model for the main experiment: `glm-5.3-flash`.**

Criteria, applied in this order (a model that fails a criterion is excluded):
1. Pipeline reliability: no timeouts, no edit-format errors, no scope violations
2. Success rate: runs fully solved (acceptance score = max)
3. Consistency between repetition 1 and 2
4. Efficiency: duration, iterations, tokens

| Model | Fully solved | Problems |
|---|---|---|
| glm-5.3-flash | 4/6 | none |
| qwen3-coder-next | 1/6 | edit-format errors, compile error, read-only file edited (run 03) |
| deepseek-v4-flash-0731 | 2/6 | 3/6 runs timed out due to repetition loops (runs 05, 07, 12) |

- glm-5.3-flash was the only model without technical failures, had the highest success rate and identical scores in both repetitions.
- Run 17 (qwen, P01 r2) failed because of a Docker build error, not because of the model. This does not change the selection.
- Flash / mid-size models were chosen on purpose: a top model would solve many tasks with minimal context, so differences between K1–K3 would not be visible (ceiling effect). Shorter response times also allow all 90 runs within the available time.
- P03 criteria 5 and 6 failed for all models because the rename button was covered by `.title-bar` in the Cypress viewport (test issue, not a model issue). Consequence: acceptance tests of the main experiment are validated against `baseline` **and** a reference solution.


