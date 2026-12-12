#!/usr/bin/env bash
# Removes runs that have to be repeated (infrastructure errors, interrupted runs):
# moves their raw folder to <study>/results/raw/_repeated/, removes their row from results.csv
# and deletes their branch locally and on GitHub.
# Usage (from the repository root): bash scripts/utils/reset_runs.sh <run_id>... [--study main]
set -uo pipefail
STUDY=main; IDS=()
while [[ $# -gt 0 ]]; do
  case $1 in --study) STUDY=$2; shift 2 ;; *) IDS+=("$1"); shift ;; esac
done
CSV=$STUDY/results/results.csv; RAW=$STUDY/results/raw; TODOTCHI=to-dotchi-bachelor

docker compose -f "$TODOTCHI/docker-compose.yml" down -v > /dev/null 2>&1
git -C "$TODOTCHI" reset --hard -q; git -C "$TODOTCHI" clean -fdq; git -C "$TODOTCHI" checkout -q main
mkdir -p "$RAW/_repeated"

for ID in "${IDS[@]}"; do
  BRANCH=$(grep "^$ID," "$STUDY/run-order.csv" | cut -d, -f7 | tr -d '\r')
  echo "=== run $ID ($BRANCH)"
  for d in "$RAW/${ID}_"*; do [[ -d $d ]] && mv "$d" "$RAW/_repeated/" && echo "  moved $d"; done
  grep -v "^$ID," "$CSV" > "$CSV.tmp" && mv "$CSV.tmp" "$CSV"
  git -C "$TODOTCHI" branch -D "$BRANCH" 2>/dev/null && echo "  local branch deleted"
  git -C "$TODOTCHI" push -q origin --delete "$BRANCH" 2>/dev/null && echo "  remote branch deleted"
done
git -C "$TODOTCHI" status --short
