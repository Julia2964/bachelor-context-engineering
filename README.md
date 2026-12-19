# Context Engineering for AI Coding Agents

Repository for my bachelor's thesis at Hochschule der Medien Stuttgart:
**Context Engineering für KI-Coding-Agenten – Entwicklung und Vergleich des Kontextbedarfs in unterschiedlichen Aufgabenbereichen**

## Experiment

An AI coding agent ([Aider](https://aider.chat) 0.86.2 with `glm-5.3-flash` via SAIA) solves 10 tasks in the
[To-Dotchi](https://github.com/Julia2964/to-dotchi-bachelor) project (frontend, backend, database, communication,
testing; one simple and one complex task each) at three cumulative context levels:

- **K1:** task-relevant files
- **K2:** K1 + project structure document
- **K3:** K2 + entire repository

10 tasks × 3 context levels × 3 repetitions = **90 runs**, evaluated with automated acceptance tests,
token usage, iterations, duration and a blinded manual code review. A pilot study (18 runs) validated the
pipeline and selected the model.

## Where to find what

| Content | Location |
|---|---|
| Task descriptions | `main/tasks/<task>/task.md` |
| Acceptance criteria | `main/tasks/<task>/notes.md` |
| Context files | K1: `main/tasks/<task>/context-K1.txt` · K2: `shared-context/project-structure.md` · K3: `shared-context/k3-files.txt` |
| Acceptance tests | `main/acceptance/` |
| Pipeline scripts | `scripts/` (see `scripts/README.md`) |
| Aider configuration | `config/.aider.conf.yml` |
| Design decisions | `docs/experiment-decisions.md` |
| Raw output per run | `main/results/raw/` |
| Results per run / per task and level | `evaluation/evaluation.csv` / `evaluation/summary_data.csv` |
| Code review | `evaluation/` (see `evaluation/README.md`) |
| Pilot study | `pilot/` |
| Starting state, reference solutions, run solutions | tag `baseline`, branches `reference/<task>` and `main-exp/…` in `to-dotchi-bachelor` |

## Running

Requirements (tested with Git Bash on Windows): Docker, `jq`, `curl`, Node.js, Python 3, Aider 0.86.2, an API key for an OpenAI-compatible endpoint.

```bash
git clone --recurse-submodules https://github.com/Julia2964/bachelor-context-engineering.git
cp .env.example .env                                   # add your API key
scripts/run_batch.sh --study main --run 01 --dry-run   # show what a run does
scripts/run_batch.sh --study main --run 01             # run it
```

