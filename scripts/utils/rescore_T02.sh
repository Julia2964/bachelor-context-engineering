#!/usr/bin/env bash
# Rescores the T02 runs of block 1 after the fix of main/acceptance/T02/ui.cy.js
# (IonButton: aria-label matched 2 elements). Previous results are moved to acceptance-v1/.
# Usage (from the repository root): bash scripts/utils/rescore_T02.sh

set -uo pipefail

RUNS=(02_T02_K1_glm-5.3-flash_r1 04_T02_K2_glm-5.3-flash_r1 06_T02_K3_glm-5.3-flash_r1 09_T02_K1_glm-5.3-flash_r2)
C=(docker compose -f to-dotchi-bachelor/docker-compose.yml)

set -a; source main/acceptance/.env; set +a

# --- 1. Rescore each run from its branch ---
for RUN in "${RUNS[@]}"; do
  ID=${RUN%%_*}
  BRANCH=$(grep "^$ID," main/run-order.csv | cut -d, -f7 | tr -d '\r')
  OUT=main/results/raw/$RUN
  echo "=== $RUN ($BRANCH)"

  git -C to-dotchi-bachelor checkout -q "$BRANCH" || { echo "checkout failed"; exit 1; }
  "${C[@]}" down -v > /dev/null 2>&1
  "${C[@]}" up --build -d > /dev/null 2>&1
  until "${C[@]}" logs app 2>&1 | grep -q "Started DemoApplication"; do sleep 5; done
  "${C[@]}" cp seed-data/seed.sql db:/tmp/seed.sql
  MSYS_NO_PATHCONV=1 "${C[@]}" exec -T db psql -U postgres -d postgres -f /tmp/seed.sql > /dev/null

  mkdir -p "$OUT/acceptance-v1"
  mv "$OUT"/acceptance.json "$OUT"/acceptance.jsonl "$OUT"/acceptance.txt "$OUT/acceptance-v1/"
  [[ -d $OUT/screenshots ]] && mv "$OUT/screenshots" "$OUT/acceptance-v1/"

  bash main/acceptance/run_acceptance.sh T02 "$OUT" > "$OUT/acceptance.txt" 2>&1
  grep '^SCORE' "$OUT/acceptance.txt"
done

"${C[@]}" down -v > /dev/null 2>&1
git -C to-dotchi-bachelor checkout -q main

# --- 2. Write the new scores to results.csv ---
for RUN in "${RUNS[@]}"; do
  ID=${RUN%%_*}
  S=$(jq -r .score < "main/results/raw/$RUN/acceptance.json" | tr -d '\r')
  awk -F, -v OFS=, -v id="$ID" -v s="$S" \
    '$1==id { $19=s; $22=($22=="" ? "rescored after T02 test fix" : $22 "; rescored after T02 test fix") } 1' \
    main/results/results.csv > main/results/results.tmp && mv main/results/results.tmp main/results/results.csv
done

echo "=== results.csv (T02)"
grep ",T02," main/results/results.csv
