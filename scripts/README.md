# Scripts

All scripts are run from the repository root in Git Bash.

## `run_batch.sh`

Runs the agent runs of a study in the order of `<study>/run-order.csv`.
Per run: branch from `baseline` → Aider → git results → checks → app + seed
→ acceptance tests → row in `<study>/results/results.csv` → clean up.

| Option | Meaning | Default |
|---|---|---|
| `--study <name>` | study folder (`pilot` or `main`) | `pilot` |
| `--block <n>` | only runs of this block | all blocks |
| `--run <id>` | only this run | all runs |
| `--dry-run` | only print the Aider commands, change nothing | off |
| `--push` | push each run branch of To-Dotchi to origin | off |

Examples:

    scripts/run_batch.sh --block 1 --dry-run
    scripts/run_batch.sh --run 06
    scripts/run_batch.sh --study pilot --block 1 --push

Notes:
- Runs already in `results.csv` are skipped, so an interrupted batch can be restarted.
- To repeat a run: delete its row in `results.csv` and its branch in `to-dotchi-bachelor`.
- Requirements: Docker running, `.env` with the SAIA key, To-Dotchi clean on `main`.
- Each batch writes a log to `<study>/results/batch_<date>.log`.
- Currently only `pilot` is supported (context level K2, tasks P01–P03).

## `utils/append_result.sh`

Collects the metrics of one run from its output folder and appends one row to `results.csv`.
Called by `run_batch.sh`; see the header of the script for details.
