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
### Duration
Wall-clock time of the agent run (start of Aider until Aider exits). Build, checks and acceptance tests are logged separately.

## Agent configuration

| Setting | Value | Reason |
|---|---|---|
| Agent | Aider (version: _fill in_) | fixed for all runs |
| Edit format | `diff` | same for all models; edit-format errors are part of the comparison |
| Repo map | disabled (`map-tokens: 0`) | context is controlled only via the context levels |
| Auto commits | enabled | every agent step is traceable as a commit |
| Weak model | same as main model | no other model involved in a run |
| Confirmations | `yes-always` | runs without human interaction |

## Runs

- Each run starts on a new branch from tag `baseline` in `to-dotchi-bachelor`.
- Branch name: `<study>/<task>/<context>/<model>/r<repetition>`, e.g. `pilot/P01/K2/qwen3-coder-next/r1`
- Run order is randomised within blocks (one block = one repetition), seed 42. See `pilot/run-order.csv`.
- Results per run: `pilot/results/raw/<run_id>_<task>_<model>_r<repetition>/`
## Preliminary study (pilot)

- 3 tasks (P01 FE-S, P02 BE-S, P03 CO-C) × 3 models × 2 repetitions = 18 runs
- Context level fixed at K2
- Models: glm-5.3-flash, qwen3-coder-next, deepseek-v4-flash-0731
- Goal: validate the experiment pipeline and select the model for the main experiment

