"""Generates main/run-order.csv for the main experiment.

Order: by task area (frontend -> backend -> database -> communication -> testing).
Each area = 2 tasks x 3 context levels x 3 repetitions = 18 runs, split into 2 blocks of 9.
Constrained randomisation: every task/context combination occurs at least once
in each block; the third repetitions are split randomly 3/3 between the blocks.
The order inside a block is random. Seed fixed for reproducibility.
"""
import csv
import random
from collections import Counter

SEED = 42
MODEL = "glm-5.3-flash"
CONTEXTS = ["K1", "K2", "K3"]
AREAS = [
    ("frontend",      ["T01", "T02"]),
    ("backend",       ["T03", "T04"]),
    ("database",      ["T05", "T06"]),
    ("communication", ["T07", "T08"]),
    ("testing",       ["T09", "T10"]),
]

rng = random.Random(SEED)
rows, run_id, block_no = [], 1, 1
for area, tasks in AREAS:
    conds = [(t, k) for t in tasks for k in CONTEXTS]   # 6 combinations
    third = conds[:]
    rng.shuffle(third)                                  # which 3rd repetitions go to which block
    blocks = [conds + third[:3], conds + third[3:]]     # 9 runs each
    rep = Counter()
    for block in blocks:
        rng.shuffle(block)
        for task, ctx in block:
            rep[(task, ctx)] += 1
            r = rep[(task, ctx)]
            rows.append([f"{run_id:02d}", task, ctx, MODEL, r, block_no,
                         f"main-exp/{task}/{ctx}/{MODEL}/r{r}"])
            run_id += 1
        block_no += 1

with open("main/run-order.csv", "w", newline="") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(["run_id", "task", "context", "model", "repetition", "block", "branch"])
    w.writerows(rows)
print(f"{len(rows)} runs in {block_no - 1} blocks written to main/run-order.csv")
