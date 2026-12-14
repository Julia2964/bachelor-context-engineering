#!/usr/bin/env bash
# Rescores all runs of one task that are already in results.csv, after a fix of its acceptance test.
# The agent runs are not repeated: each run branch is checked out, the app is started with the seed,
# and run_acceptance.sh is run again. Previous results are moved to <run>/<archive>/.
#
# Usage (from the repository root, in Git Bash):
#   scripts/utils/rescore.sh <task> <archive> "<note>" [--study main] [--runs "<ids>"]
#   e.g. scripts/utils/rescore.sh T02 acceptance-v2 "rescored after T02 test fix 2"
#   only some runs: ... --runs "90"  (run ids separated by spaces)
#
# Preconditions: to-dotchi-bachelor clean and on main, no batch running, Docker running.

set -uo pipefail

TASK=${1:-}; ARCHIVE=${2:-}; NOTE=${3:-}; STUDY=main; ONLY_RUNS=""
shift 3 2>/dev/null
while [[ $# -gt 0 ]]; do
  case $1 in
    --study) STUDY=$2; shift 2 ;;
    --runs)  ONLY_RUNS=" $2 "; shift 2 ;;     # e.g. --runs "90" or --runs "73 74"
    *) echo "unknown option $1" >&2; exit 1 ;;
  esac
done
if [[ -z $TASK || -z $ARCHIVE || -z $NOTE ]]; then
  echo "Usage: $0 <task> <archive> \"<note>\" [--study main]" >&2; exit 1
fi

TODOTCHI=to-dotchi-bachelor
C=(docker compose -f "$TODOTCHI/docker-compose.yml")
CSV=$STUDY/results/results.csv
RAW=$STUDY/results/raw

[[ -z $(git -C "$TODOTCHI" status --porcelain) ]] || { echo "$TODOTCHI has uncommitted changes" >&2; exit 1; }
if [[ -f $STUDY/acceptance/.env ]]; then set -a; source "$STUDY/acceptance/.env"; set +a; fi

# run_id and branch of all runs of the task in results.csv
mapfile -t ROWS < <(tr -d '\r' < "$CSV" | awk -F, -v t="$TASK" 'NR > 1 && $2 == t { print $1 "," $6 }')
[[ ${#ROWS[@]} -gt 0 ]] || { echo "no runs of $TASK in $CSV" >&2; exit 1; }

for row in "${ROWS[@]}"; do
  IFS=, read -r ID BRANCH <<< "$row"
  [[ -n $ONLY_RUNS && $ONLY_RUNS != *" $ID "* ]] && continue
  OUT=$(ls -d "$RAW/${ID}_${TASK}_"*/ 2>/dev/null | head -1); OUT=${OUT%/}
  echo "=== run $ID ($BRANCH)"
  [[ -n $OUT ]] || { echo "  output folder missing, skipped"; continue; }
  if [[ -e $OUT/$ARCHIVE ]]; then echo "  $OUT/$ARCHIVE exists already, skipped"; continue; fi

  git -C "$TODOTCHI" checkout -q "$BRANCH" || { echo "  checkout failed"; exit 1; }
  "${C[@]}" down -v > /dev/null 2>&1
  "${C[@]}" up --build -d > /dev/null 2>&1
  waited=0
  until "${C[@]}" logs app 2>&1 | grep -q "Started DemoApplication"; do
    sleep 5; waited=$((waited + 5))
    (( waited < 300 )) || { echo "  app did not start, skipped"; continue 2; }
  done
  "${C[@]}" cp seed-data/seed.sql db:/tmp/seed.sql
  MSYS_NO_PATHCONV=1 "${C[@]}" exec -T db psql -U postgres -d postgres -f /tmp/seed.sql > /dev/null

  mkdir -p "$OUT/$ARCHIVE"
  for f in acceptance.json acceptance.jsonl acceptance.txt screenshots; do
    [[ -e $OUT/$f ]] && mv "$OUT/$f" "$OUT/$ARCHIVE/"
  done

  bash "$STUDY/acceptance/run_acceptance.sh" "$TASK" "$OUT" > "$OUT/acceptance.txt" 2>&1
  grep '^SCORE' "$OUT/acceptance.txt"

  # new score into results.csv (column 19 acceptance_score), note into column 22
  S=$(jq -r '.score // "NA"' < "$OUT/acceptance.json" | tr -d '\r')
  awk -F, -v OFS=, -v id="$ID" -v s="$S" -v n="$NOTE" \
    '$1 == id { $19 = s; $22 = ($22 == "" ? n : $22 "; " n) } 1' "$CSV" > "$CSV.tmp" && mv "$CSV.tmp" "$CSV"
done

"${C[@]}" down -v > /dev/null 2>&1
git -C "$TODOTCHI" checkout -q main

echo "=== $CSV ($TASK)"
grep ",$TASK," "$CSV" | cut -d, -f1,3,5,19,20,22
