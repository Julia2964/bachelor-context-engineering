# Evaluation

Manual code review of the agent runs of the main experiment (stage 3 "code quality").
All other metrics (build, scope, acceptance tests, tokens, duration) are already in
`main/results/results.csv` and are not part of this folder.

## Structure

```
evaluation/
  scripts/blind_run_results.py   # blinds the runs
  review/<task>/RXXXX.diff       # blinded diff of one run (copy of raw/<run>/diff.patch)
  review/<task>/REFERENZ.diff    # diff of the reference solution (baseline..reference/<task>)
  review.csv                     # manual review, one row per run
  mapping.csv                    # blind_id -> run (do not open before all reviews are done)
```

## Blinding

The review is done blind: the reviewer does not know the context level (K1-K3) or the
repetition of a run. The script copies the diff of every run under a random ID and shuffles
the rows of `review.csv` within each task. The assignment is only stored in `mapping.csv`,
which is opened after all reviews are finished.

Runs are blinded per task in one go, so all runs of a task are shuffled together:

    python evaluation/scripts/blind_run_results.py --tasks T01 T02 T03 T04 T05 T06 T07 T08
    python evaluation/scripts/blind_run_results.py --tasks T09 T10

Already blinded runs are skipped; existing rows in `review.csv` are not changed.
Runs with an empty diff get no file and are pre-filled with `NA` / `KEINE_AENDERUNG`.

Reference diffs (from the repository root):

    for t in T01 T02 T03 T04 T05 T06 T07 T08; do
      git -C to-dotchi-bachelor diff baseline..reference/$t > evaluation/review/$t/REFERENZ.diff
    done

## Review procedure

One session per task (about 30-45 min for 9 runs).

1. Write down 3-5 project conventions relevant to the task (checklist), e.g. layering
   controller -> service -> repository, `javax` instead of `jakarta`, no `fetch` in components.
2. Open `REFERENZ.diff` next to the run diffs. The reference is an orientation, not the
   only correct solution.
3. Go through `review.csv` from top to bottom and rate each diff:

| Column | 0 | 1 | 2 |
|---|---|---|---|
| `review_konv` (conventions) | contradicts the project style | partly consistent | follows existing patterns (layers, naming) |
| `review_les` (readability) | hard to follow, unclear names | understandable with minor issues | clearly named, well structured |
| `review_angem` (appropriateness) | unnecessary parts, workarounds, commented-out code | somewhat too much or cumbersome | minimal and fitting the task |

4. If something stands out, add up to two error codes in `fehlercode` (most important first,
   separated by `;`) and a short `notiz`.
5. Record the first diff rated 0, 1 and 2 for each criterion as an anchor example and use it
   for all following ratings.

Rules:
- Only the diff is rated. Acceptance results and `mapping.csv` are not looked at during the review.
- Runs that failed a knock-out criterion are reviewed as well (only empty diffs are `NA`).
  In the analysis, the review mean is reported for all runs and for runs that passed the knock-out criteria.

## Error codes

| Code | Meaning |
|---|---|
| `OK` | nothing noticeable |
| `UNVOLLSTAENDIG` | task only partly implemented |
| `KONVENTION` | contradicts the project style |
| `KONTEXT_FALSCH` | wrong assumption about the project (e.g. invented class/method, wrong field name) |
| `SCOPE` | changes outside the task |
| `UEBERENGINEERING` | clearly more than needed |
| `KAPUTT` | breaks the build or an existing function |
| `KEINE_AENDERUNG` | empty diff |

## Consistency check

After all tasks are reviewed, 10 random diffs are rated a second time without looking at the
first rating (`review_wdh.csv`). The agreement is reported as intra-rater reliability.

## After the review

`review.csv`, `mapping.csv` and `main/results/results.csv` are merged into one table with
one row per run (`auswertung.csv`), which is the basis of the analysis.
