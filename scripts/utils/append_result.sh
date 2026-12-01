#!/usr/bin/env bash
# Collects the metrics of one run from its output folder and appends one row to results.csv.
#
# Usage (from the repository root):
#   scripts/utils/append_result.sh <results_csv> <out_dir> <run_id> <task> <context> <model> <repetition> <branch>
#   e.g. scripts/utils/append_result.sh pilot/results/results.csv \
#          pilot/results/raw/01_P02_glm-5.3-flash_r1 01 P02 K2 glm-5.3-flash 1 pilot/P02/K2/glm-5.3-flash/r1
#
# Expected files in <out_dir> (written by the run script):
#   start.txt, end.txt         ISO timestamps (date -Iseconds)
#   llm-history.txt            Aider LLM history (--llm-history-file)
#   analytics.jsonl            Aider analytics log (--analytics-log), optional
#   commits.txt                git log --oneline baseline..HEAD
#   files-changed.txt          git diff --name-only baseline..HEAD
#   backend-test.exit          exit code of ./mvnw test           (missing = not run)
#   frontend-build.exit        exit code of npm run build         (missing = not run)
#   frontend-lint.exit         exit code of npm run lint          (missing = not run)
#   acceptance.json            output of run_acceptance.sh
#
# Values that cannot be determined are written as "NA".

set -uo pipefail

if [[ $# -ne 8 ]]; then
  echo "Usage: $0 <results_csv> <out_dir> <run_id> <task> <context> <model> <repetition> <branch>" >&2
  exit 1
fi

CSV=$1 OUT=$2 RUN_ID=$3 TASK=$4 CONTEXT=$5 MODEL=$6 REP=$7 BRANCH=$8
HEADER="run_id,task,context,model,repetition,branch,start,end,duration_s,iterations,tokens_sent,tokens_received,commits,files_changed,scope_ok,build_ok,tests_ok,lint_ok,acceptance_score,acceptance_max,infra_error,notes"

# jq.exe on Windows prints \r\n, so strip \r from every value
clean() { tr -d '\r\n'; }

# --- Time ---
START=$( [[ -f $OUT/start.txt ]] && clean < "$OUT/start.txt" || echo NA )
END=$(   [[ -f $OUT/end.txt   ]] && clean < "$OUT/end.txt"   || echo NA )
if [[ $START != NA && $END != NA ]]; then
  DURATION=$(( $(date -d "$END" +%s) - $(date -d "$START" +%s) ))
else
  DURATION=NA
fi

# --- Iterations: one per LLM response (commit messages are not in the LLM history) ---
if [[ -f $OUT/llm-history.txt ]]; then
  ITERATIONS=$(grep -c "LLM RESPONSE" "$OUT/llm-history.txt")
else
  ITERATIONS=NA
fi

# --- Tokens: sum over all message_send events of the analytics log ---
TOKENS_SENT=NA TOKENS_RECEIVED=NA
if [[ -s $OUT/analytics.jsonl ]]; then
  TOKENS_SENT=$(jq -rs '[.[] | select(.event == "message_send") | .properties.prompt_tokens // 0] | add // "NA"' \
    "$OUT/analytics.jsonl" | clean)
  TOKENS_RECEIVED=$(jq -rs '[.[] | select(.event == "message_send") | .properties.completion_tokens // 0] | add // "NA"' \
    "$OUT/analytics.jsonl" | clean)
fi

# --- Commits and changed files ---
# number of non-empty lines, NA if the file is missing
count_lines() {
  if [[ -f $1 ]]; then grep -c . "$1" || true; else echo NA; fi
}
COMMITS=$(count_lines "$OUT/commits.txt")
FILES_CHANGED=$(count_lines "$OUT/files-changed.txt")

# --- Scope: changed files must be in the allowed area of the task ---

# Left from pilot test
#case $TASK in
#  P01) ALLOWED='^to-dotchi-frontend/src/' ; FORBIDDEN='^$' ;;
#  P02) ALLOWED='^to-dotchi-backend/src/main/' ; FORBIDDEN='DataInitializer' ;;
#  P03) ALLOWED='^to-dotchi-(frontend/src|backend/src/main)/' ; FORBIDDEN='DataInitializer|/entity/' ;;
#  *)   ALLOWED='.' ; FORBIDDEN='^$' ;;
#esac

#For main test
BE=to-dotchi-backend/src/main/java/com/todotchi/backend
case $TASK in
  # --- pilot ---
  P01) ALLOWED='^to-dotchi-frontend/src/' ; FORBIDDEN='^$' ;;
  P02) ALLOWED='^to-dotchi-backend/src/main/' ; FORBIDDEN='DataInitializer' ;;
  P03) ALLOWED='^to-dotchi-(frontend/src|backend/src/main)/' ; FORBIDDEN='DataInitializer|/entity/' ;;
  # --- main experiment (scope rules from main/tasks/<task>/notes.md) ---
  # frontend only
  T01|T02) ALLOWED='^to-dotchi-frontend/src/' ; FORBIDDEN='^$' ;;
  # backend source, T03 also backend pom.xml
  T03) ALLOWED='^to-dotchi-backend/(src/main/|pom\.xml$)' ; FORBIDDEN='DataInitializer' ;;
  T04) ALLOWED='^to-dotchi-backend/src/main/' ; FORBIDDEN='DataInitializer' ;;
  # entity, service, repository; T06 also the migration script
  T05) ALLOWED="^$BE/(entity|service|repository)/" ; FORBIDDEN='^$' ;;
  T06) ALLOWED="^($BE/(entity|service|repository)/|to-dotchi-backend/src/main/resources/db/migrate-todo-account\.sql$)" ; FORBIDDEN='^$' ;;
  # frontend + backend source
  T07|T08) ALLOWED='^to-dotchi-(frontend/src|backend/src/main)/' ; FORBIDDEN='DataInitializer' ;;
  # tests only, T10 also backend pom.xml
  T09) ALLOWED='^to-dotchi-backend/src/test/' ; FORBIDDEN='^$' ;;
  T10) ALLOWED='^to-dotchi-backend/(src/test/|pom\.xml$)' ; FORBIDDEN='^$' ;;
  *)   ALLOWED='.' ; FORBIDDEN='^$' ;;
esac
if [[ -f $OUT/files-changed.txt ]]; then
  if grep -vE "$ALLOWED" "$OUT/files-changed.txt" | grep -q . \
     || grep -E "$FORBIDDEN" "$OUT/files-changed.txt" | grep -q .; then
    SCOPE_OK=0
  else
    SCOPE_OK=1
  fi
else
  SCOPE_OK=NA
fi

# --- Checks: 1 = exit code 0, 0 = failed, NA = not run ---
check() {
  local f=$OUT/$1.exit
  [[ -f $f ]] || { echo NA; return; }
  [[ $(clean < "$f") == 0 ]] && echo 1 || echo 0
}
TESTS_OK=$(check backend-test)
BUILD_FE=$(check frontend-build)
LINT_OK=$(check frontend-lint)
# build_ok: backend build is part of ./mvnw test; frontend build counts if it was run
if [[ $BUILD_FE != NA ]]; then
  BUILD_OK=$BUILD_FE
  [[ $TESTS_OK == 0 ]] && BUILD_OK=0
else
  BUILD_OK=$TESTS_OK
fi

# --- Acceptance ---
ACC_SCORE=NA ACC_MAX=NA INFRA=NA
if [[ -f $OUT/acceptance.json ]]; then
  ACC_SCORE=$(jq -r '.score // "NA"' "$OUT/acceptance.json" | clean)
  ACC_MAX=$(jq -r '.max_score' "$OUT/acceptance.json" | clean)
  INFRA=$(jq -r 'if .infrastructure_error then 1 else 0 end' "$OUT/acceptance.json" | clean)
fi

# --- Notes: lines of notes.txt joined with "; " (commas/quotes removed for the CSV) ---
NOTES=""
if [[ -s $OUT/notes.txt ]]; then
  NOTES=$(tr -d '\r"' < "$OUT/notes.txt" | grep . | tr ',' ';' | paste -sd '|' - | sed 's/|/; /g')
fi

# --- Write row ---
[[ -f $CSV ]] || echo "$HEADER" > "$CSV"
if cut -d, -f1 "$CSV" | grep -qx "$RUN_ID"; then
  echo "Run $RUN_ID already in $CSV, not appended" >&2
  exit 0
fi

ROW="$RUN_ID,$TASK,$CONTEXT,$MODEL,$REP,$BRANCH,$START,$END,$DURATION,$ITERATIONS,$TOKENS_SENT,$TOKENS_RECEIVED,$COMMITS,$FILES_CHANGED,$SCOPE_OK,$BUILD_OK,$TESTS_OK,$LINT_OK,$ACC_SCORE,$ACC_MAX,$INFRA,$NOTES"
echo "$ROW" >> "$CSV"
echo "Appended run $RUN_ID: $ROW"
