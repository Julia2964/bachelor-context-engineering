"""Merge the blinded code review with the pipeline results.

Inputs (from the repository root):
    evaluation/review.csv      manual code review (blind_id)
    evaluation/mapping.csv     blind_id -> run_id
    main/results/results.csv   pipeline results per run
    main/results/raw/<run>/diff.patch, evaluation/review/<task>/REFERENZ.diff

Outputs:
    evaluation/auswertung.csv      one row per run with all values
    evaluation/zusammenfassung.csv one row per task and context level

Usage (from the repository root, Git Bash):
    python evaluation/scripts/merge_results.py
"""

import csv
from collections import defaultdict
from pathlib import Path
from statistics import mean

EVAL = Path("evaluation")
RESULTS = Path("main/results")

AREAS = {
    "T01": ("Frontend", "einfach"), "T02": ("Frontend", "komplex"),
    "T03": ("Backend", "einfach"), "T04": ("Backend", "komplex"),
    "T05": ("Datenbank", "einfach"), "T06": ("Datenbank", "komplex"),
    "T07": ("Kommunikation", "einfach"), "T08": ("Kommunikation", "komplex"),
    "T09": ("Testing", "einfach"), "T10": ("Testing", "komplex"),
}

FIELDS = [
    "run_id", "blind_id", "task", "bereich", "komplexitaet", "kontextstufe", "durchlauf",
    "build_ok", "regression_ok", "scope_ok", "lint_ok", "ko_ok",
    "kriterien_bestanden", "kriterien_gesamt", "erfuellungsgrad", "erfolg",
    "diff_zeilen", "diff_zeilen_ref", "diff_verhaeltnis",
    "review_konv", "review_les", "review_angem", "review_punkte", "fehlercode", "notiz",
    "tokens_input", "tokens_output", "tokens_gesamt", "iterationen", "laufzeit_s",
    "infra_error", "pipeline_notes",
]


def read_csv(path):
    with path.open(newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def write_csv(path, fields, rows):
    with path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)


def num(value):
    """Return int/float for numeric strings, None for NA or empty."""
    if value in (None, "", "NA"):
        return None
    try:
        return int(value)
    except ValueError:
        return float(value)


def changed_lines(diff_path):
    """Added + deleted lines of a unified diff (file headers excluded)."""
    if not diff_path.exists():
        return 0
    count = 0
    with diff_path.open(encoding="utf-8", errors="replace") as f:
        for line in f:
            if line.startswith(("+++", "---")):
                continue
            if line.startswith(("+", "-")):
                count += 1
    return count


def fmt(value, digits=3):
    if value is None:
        return "NA"
    if isinstance(value, float):
        return f"{value:.{digits}f}"
    return str(value)


def build_runs():
    review = {r["blind_id"]: r for r in read_csv(EVAL / "review.csv")}
    mapping = {r["run_id"]: r for r in read_csv(EVAL / "mapping.csv")}
    ref_lines = {
        task: changed_lines(EVAL / "review" / task / "REFERENZ.diff") for task in AREAS
    }

    rows = []
    for res in read_csv(RESULTS / "results.csv"):
        m = mapping.get(res["run_id"])
        if m is None:
            raise SystemExit(f"Run {res['run_id']} is missing in mapping.csv")
        rev = review[m["blind_id"]]
        task = res["task"]
        area, complexity = AREAS[task]

        build_ok, scope_ok = num(res["build_ok"]), num(res["scope_ok"])
        regression_ok = num(res["tests_ok"])  # NA = no existing tests for this area
        ko_ok = int(build_ok == 1 and scope_ok == 1 and regression_ok in (1, None))

        passed, total = num(res["acceptance_score"]), num(res["acceptance_max"])
        fulfillment = (passed / total) if (ko_ok and passed is not None and total) else 0.0
        success = int(fulfillment == 1.0)

        diff_lines = changed_lines(RESULTS / "raw" / m["raw_dir"] / "diff.patch")
        ref = ref_lines[task]
        ratio = diff_lines / ref if ref else None

        scores = [num(rev[k]) for k in ("review_konv", "review_les", "review_angem")]
        review_sum = sum(scores) if None not in scores else None

        tokens_in, tokens_out = num(res["tokens_sent"]), num(res["tokens_received"])
        tokens_total = tokens_in + tokens_out if None not in (tokens_in, tokens_out) else None

        rows.append({
            "run_id": res["run_id"], "blind_id": m["blind_id"], "task": task,
            "bereich": area, "komplexitaet": complexity,
            "kontextstufe": res["context"], "durchlauf": res["repetition"],
            "build_ok": fmt(build_ok), "regression_ok": fmt(regression_ok),
            "scope_ok": fmt(scope_ok), "lint_ok": res["lint_ok"], "ko_ok": ko_ok,
            "kriterien_bestanden": fmt(passed), "kriterien_gesamt": fmt(total),
            "erfuellungsgrad": fmt(fulfillment), "erfolg": success,
            "diff_zeilen": diff_lines, "diff_zeilen_ref": ref, "diff_verhaeltnis": fmt(ratio, 2),
            "review_konv": rev["review_konv"], "review_les": rev["review_les"],
            "review_angem": rev["review_angem"], "review_punkte": fmt(review_sum),
            "fehlercode": rev["fehlercode"], "notiz": " ".join(rev["notiz"].split()),
            "tokens_input": fmt(tokens_in), "tokens_output": fmt(tokens_out),
            "tokens_gesamt": fmt(tokens_total), "iterationen": res["iterations"],
            "laufzeit_s": res["duration_s"], "infra_error": res["infra_error"],
            "pipeline_notes": res["notes"],
        })

    rows.sort(key=lambda r: (r["task"], r["kontextstufe"], int(r["durchlauf"])))
    return rows


def summarize(rows):
    groups = defaultdict(list)
    for r in rows:
        groups[(r["task"], r["kontextstufe"])].append(r)

    fields = [
        "task", "bereich", "komplexitaet", "kontextstufe", "laeufe",
        "erfuellungsgrad_mittel", "erfuellungsgrad_min", "erfuellungsgrad_max",
        "erfolge", "erfolgsquote", "ausreichend",
        "review_mittel_alle", "review_mittel_ko_ok", "review_konv_mittel",
        "review_les_mittel", "review_angem_mittel", "review_na",
        "tokens_mittel", "tokens_pro_erfolg", "iterationen_mittel", "laufzeit_mittel_s",
    ]

    def avg(values):
        values = [v for v in values if v is not None]
        return mean(values) if values else None

    out = []
    for (task, context), runs in sorted(groups.items()):
        fulfil = [float(r["erfuellungsgrad"]) for r in runs]
        successes = sum(r["erfolg"] for r in runs)
        tokens = [num(r["tokens_gesamt"]) for r in runs]
        known_tokens = [t for t in tokens if t is not None]
        out.append({
            "task": task, "bereich": runs[0]["bereich"], "komplexitaet": runs[0]["komplexitaet"],
            "kontextstufe": context, "laeufe": len(runs),
            "erfuellungsgrad_mittel": fmt(mean(fulfil)),
            "erfuellungsgrad_min": fmt(min(fulfil)), "erfuellungsgrad_max": fmt(max(fulfil)),
            "erfolge": successes, "erfolgsquote": fmt(successes / len(runs)),
            "ausreichend": "ja" if successes >= 2 else "nein",
            "review_mittel_alle": fmt(avg(num(r["review_punkte"]) for r in runs), 2),
            "review_mittel_ko_ok": fmt(avg(num(r["review_punkte"]) for r in runs if r["ko_ok"]), 2),
            "review_konv_mittel": fmt(avg(num(r["review_konv"]) for r in runs), 2),
            "review_les_mittel": fmt(avg(num(r["review_les"]) for r in runs), 2),
            "review_angem_mittel": fmt(avg(num(r["review_angem"]) for r in runs), 2),
            "review_na": sum(1 for r in runs if r["review_punkte"] == "NA"),
            "tokens_mittel": fmt(avg(tokens), 0),
            "tokens_pro_erfolg": fmt(sum(known_tokens) / successes, 0) if successes else "NA",
            "iterationen_mittel": fmt(avg(num(r["iterationen"]) for r in runs), 1),
            "laufzeit_mittel_s": fmt(avg(num(r["laufzeit_s"]) for r in runs), 0),
        })
    return fields, out


def main():
    rows = build_runs()
    write_csv(EVAL / "auswertung.csv", FIELDS, rows)
    fields, summary = summarize(rows)
    write_csv(EVAL / "zusammenfassung.csv", fields, summary)
    print(f"auswertung.csv:      {len(rows)} runs")
    print(f"zusammenfassung.csv: {len(summary)} task/context combinations")


if __name__ == "__main__":
    main()
