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
| K3 | Entire repository | _to be defined before the main experiment_ |

The pilot uses K2 only.

### Selection of task-relevant files (K1)

- **Editable files (`--file`):** the files expected to change, as listed under
  "Expected solution" in the task's `notes.md`.
- **Read-only files (`--read`):** types and classes that are used directly at the
  code locations to be changed (e.g. DTOs, entities, enums, repository interfaces,
  frontend type definitions). Only one level of dependencies is included; other
  imports of the changed files are not added.
- New files that a solution may create are not part of the context; the agent has to create them itself.
- The file list of each task is stored in `<task folder>/context-K2.txt` and stays the same for all runs of that task.

Main experiment: the editable files are taken from the diff of my own reference solution
(`git diff --name-only baseline..<reference branch>`), the read-only files follow the same rule as above.

### Project structure document (K2)

`shared-context/project-structure.md` describes the tech stack, the file tree,
the architecture and data flow, the data model and the API endpoints.
It is the same for all tasks and is not changed after it was committed
(commit: e6d76c40b60a999ae8fa865729065288d4bff1ab).
- The file tree in the structure document contains all source, test, build and run configuration files; project metadata, editor/platform configuration and static placeholder files are omitted.
- Size: 3,109 tokens (approximation via Aider `/tokens`, default tokenizer; actual token counts per model are taken from the run logs).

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
## Preliminary study (pilot)

- 3 tasks (P01 FE-S, P02 BE-S, P03 CO-C) × 3 models × 2 repetitions = 18 runs
- Context level fixed at K2
- Models: glm-5.3-flash, qwen3-coder-next, deepseek-v4-flash-0731
- Goal: validate the experiment pipeline and select the model for the main experiment



