"""Blind the agent runs for the manual code review.

For every run in <study>/results/results.csv, the diff (raw/<run>/diff.patch) is copied
to evaluation/review/<task>/<blind_id>.diff under a random ID. The assignment
blind_id -> run is written to evaluation/mapping.csv (do not open until all reviews are done).
evaluation/review.csv gets one empty row per run, shuffled within each task.

Runs with an empty diff get no file; their row is pre-filled with NA / KEINE_AENDERUNG.
Runs that are already in mapping.csv are skipped, so the script can be run again
after new runs (e.g. T09/T10) without changing existing reviews.

Usage (from the repository root, Git Bash):
    python evaluation/scripts/verblinden.py            # study "main"
    python evaluation/scripts/verblinden.py --study main --tasks T09 T10
"""

import argparse
import csv
import random
import secrets
import shutil
import string
from pathlib import Path

ALPHABET = string.ascii_uppercase + string.digits
MAPPING_FIELDS = ["blind_id", "run_id", "task", "context", "repetition", "raw_dir"]
REVIEW_FIELDS = ["blind_id", "task", "review_konv", "review_les", "review_angem", "fehlercode", "notiz"]


def read_csv(path):
    if not path.exists():
        return []
    with path.open(newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def append_csv(path, fields, rows):
    new_file = not path.exists()
    with path.open("a", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fields)
        if new_file:
            writer.writeheader()
        writer.writerows(rows)


def new_blind_id(used):
    while True:
        blind_id = "R" + "".join(secrets.choice(ALPHABET) for _ in range(4))
        if blind_id not in used:
            used.add(blind_id)
            return blind_id


def find_raw_dir(raw_root, run):
    # folder name: <run_id>_<task>_<context>_<model>_r<repetition>
    pattern = f"{run['run_id']}_{run['task']}_{run['context']}_*_r{run['repetition']}"
    matches = sorted(raw_root.glob(pattern))
    if len(matches) != 1:
        raise SystemExit(f"Run {run['run_id']}: expected 1 raw folder for '{pattern}', found {len(matches)}")
    return matches[0]


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--study", default="main")
    parser.add_argument("--out", default="evaluation")
    parser.add_argument("--tasks", nargs="*", help="only these tasks (default: all)")
    args = parser.parse_args()

    results_dir = Path(args.study) / "results"
    out = Path(args.out)
    mapping_path = out / "mapping.csv"
    review_path = out / "review.csv"

    runs = read_csv(results_dir / "results.csv")
    mapping = read_csv(mapping_path)
    done = {row["run_id"] for row in mapping}
    used_ids = {row["blind_id"] for row in mapping}

    new_mapping, new_review = [], []
    for run in runs:
        if run["run_id"] in done or (args.tasks and run["task"] not in args.tasks):
            continue
        raw_dir = find_raw_dir(results_dir / "raw", run)
        diff = raw_dir / "diff.patch"
        blind_id = new_blind_id(used_ids)

        review_row = {f: "" for f in REVIEW_FIELDS}
        review_row.update(blind_id=blind_id, task=run["task"])
        if not diff.exists() or diff.stat().st_size == 0:
            review_row.update(review_konv="NA", review_les="NA", review_angem="NA", fehlercode="KEINE_AENDERUNG")
        else:
            target = out / "review" / run["task"] / f"{blind_id}.diff"
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(diff, target)

        new_mapping.append({
            "blind_id": blind_id, "run_id": run["run_id"], "task": run["task"],
            "context": run["context"], "repetition": run["repetition"], "raw_dir": raw_dir.name,
        })
        new_review.append(review_row)

    if not new_mapping:
        print("Nothing to do: all runs are already blinded.")
        return

    # shuffle within each task, tasks in order
    random.SystemRandom().shuffle(new_review)
    new_review.sort(key=lambda r: r["task"])
    new_mapping.sort(key=lambda r: r["blind_id"])  # order of mapping.csv reveals nothing

    out.mkdir(parents=True, exist_ok=True)
    append_csv(mapping_path, MAPPING_FIELDS, new_mapping)
    append_csv(review_path, REVIEW_FIELDS, new_review)

    empty = sum(1 for r in new_review if r["fehlercode"] == "KEINE_AENDERUNG")
    print(f"Blinded {len(new_mapping)} runs ({empty} with empty diff, pre-filled as NA).")
    print(f"Diffs:   {out / 'review'}/<task>/")
    print(f"Review:  {review_path}")
    print(f"Mapping: {mapping_path}  (do not open before all reviews are done)")


if __name__ == "__main__":
    main()
