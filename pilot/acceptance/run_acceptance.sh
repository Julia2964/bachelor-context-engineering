#!/usr/bin/env bash
# Runs the acceptance checks of one pilot task against the running app.
#
# Usage (from the repository root):
#   pilot/acceptance/run_acceptance.sh <task> <output_dir>
#   e.g. pilot/acceptance/run_acceptance.sh P02 pilot/results/raw/04_P02_qwen3-coder-next_r1
#
# Preconditions:
#   - app and database are running (docker compose) with the agent's code
#   - seed-data/seed.sql has been loaded on a fresh database
#   - `npm ci` has been run once in pilot/acceptance
#   - for UI checks: CYPRESS_USER_A_PASSWORD / CYPRESS_USER_B_PASSWORD are set
#
# Output in <output_dir>:
#   acceptance.jsonl  one line per checked criterion
#   acceptance.json   summary with score and max_score
#
# Exit codes: 0 = checks ran (score may be anything), 1 = usage error, 2 = test infrastructure error

set -uo pipefail

TASK=${1:-}
OUT_DIR=${2:-}
if [[ -z $TASK || -z $OUT_DIR ]]; then
  echo "Usage: $0 <P01|P02|P03> <output_dir>" >&2; exit 1
fi

declare -A MAX_SCORE=([P01]=5 [P02]=6 [P03]=7)
if [[ -z ${MAX_SCORE[$TASK]:-} ]]; then
  echo "Unknown task: $TASK" >&2; exit 1
fi

ACC_DIR=$(cd "$(dirname "$0")" && pwd)
ROOT_DIR=$(cd "$ACC_DIR/../.." && pwd)
TASK_DIR="$ACC_DIR/$TASK"

mkdir -p "$OUT_DIR"
OUT_DIR=$(cd "$OUT_DIR" && pwd)
# shellcheck source=lib/common.sh
source "$ACC_DIR/lib/common.sh"

export TASK
export RESULT_FILE="$OUT_DIR/acceptance.jsonl"
# docker.exe needs a Windows path when running in Git Bash
export COMPOSE_FILE="${COMPOSE_FILE:-$(winpath "$ROOT_DIR/to-dotchi-bachelor/docker-compose.yml")}"
: > "$RESULT_FILE"

echo "== Acceptance checks $TASK"
INFRA_ERROR=0

# 1. Task-specific test data
if [[ -f $TASK_DIR/setup.sql ]]; then
  echo "-- setup.sql"
  psql_file "$TASK_DIR/setup.sql" || INFRA_ERROR=1
fi

# 2. HTTP / SQL checks
if [[ -f $TASK_DIR/http.sh ]]; then
  echo "-- HTTP/SQL checks"
  # shellcheck source=/dev/null
  source "$TASK_DIR/http.sh"
fi

# 3. UI checks (Cypress)
if [[ -f $TASK_DIR/ui.cy.js ]]; then
  echo "-- UI checks (Cypress)"
  (cd "$ACC_DIR" && node run-cypress.js "$TASK/ui.cy.js" "$TASK" \
    "$(winpath "$RESULT_FILE")" "$(winpath "$OUT_DIR")") || INFRA_ERROR=1
fi

# 4. Summary: criteria without a result count as failed
# (files are passed via stdin, so jq.exe on Windows does not need to resolve paths)
jq -s --arg task "$TASK" --argjson max "${MAX_SCORE[$TASK]}" --argjson infra "$INFRA_ERROR" '
  (map(select(.passed) | .criterion) | unique) as $passed
  | {
      task: $task,
      score: ($passed | length),
      max_score: $max,
      passed_criteria: $passed,
      failed_criteria: ([range(1; $max + 1)] - $passed),
      infrastructure_error: ($infra == 1)
    }' < "$RESULT_FILE" | strip_cr > "$OUT_DIR/acceptance.json"

SCORE=$(jq -r '"\(.score)/\(.max_score)"' < "$OUT_DIR/acceptance.json" | strip_cr)
echo "SCORE $TASK: $SCORE"

[[ $INFRA_ERROR == 1 ]] && exit 2
exit 0
