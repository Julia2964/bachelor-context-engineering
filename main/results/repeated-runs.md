# Repeated runs and rescored runs

Rules: `docs/experiment-decisions.md` (sections "Runs" and "Validation").
Raw data of first attempts: `main/results/raw/_repeated/<run>/`.

## Repeated runs (agent run repeated)

A run is repeated if it is an infrastructure error (no model response at all: provider error,
empty response or no response within the time limit; Docker failure) or if it was interrupted by
the test machine. Runs in which the model answered and then hit the 15 min limit are not repeated
(counted as timeout = failed).

| Run | Task | Context | Rep. | First attempt | Reason | Evidence (first attempt) | Repeated on |
|---|---|---|---|---|---|---|---|
| 22 | T03 | K3 | r1 | 2026-12-07 | provider error: empty response | `console.txt`: "Empty response received from LLM", 50k sent / 0 received | … |
| 23 | T04 | K1 | r1 | 2026-12-07 | provider error: model not available | `console.txt`: "ServiceUnavailableError … No instance available for service 'glm-5.3-flash'" | … |
| 35 | T04 | K3 | r3 | 2026-12-07 | interrupted by the test machine (laptop sleep) | no checks / acceptance run, `APIConnectionError … peer closed` after wake-up, no row in results.csv | … |
| 36 | T04 | K1 | r3 | 2026-12-07 | no model response within 15 min | 0 LLM responses in `llm-history.txt`, console ends after loading the context; started directly after wake-up | … |

## Acceptance checks repeated (agent run not repeated)

| Run | Task | Reason | Evidence | Result before → after |
|---|---|---|---|---|
| 14 | T02 | error of the test tool | Cypress: "`cy.screenshot()` timed out", whole spec 7 min instead of ~1 min | 6/7 → 7/7 |

## Rescored runs after a test fix

| Task | Runs | Reason | Details |
|---|---|---|---|
| T02 | 02, 04, 06, 09 | test scored correct solutions as failed (IonButton selector; modal structure; load time) | `main/tasks/T02-frontend-complex/notes.md`, "Test fixes after block 1"; original scores in commit `c895104` |

## Not repeated (counted as failed), noted for the discussion

| Run | Task | Context | Observation |
|---|---|---|---|
| 02 | T02 | K1 | model answered, stopped while writing a file, timeout |
| 20 | T03 | K2 | Aider file mention ("pom.xml" → root pom.xml added, edits not applied), then timeout |
| 26, 30, 34 | T03 | K1, K2, K1 | Aider file mention, edits of the first answer not applied, no further edits |
