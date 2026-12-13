#!/usr/bin/env bash
# Runs the agent runs listed in a run-order CSV, one after another.
# Each run: branch from tag "baseline" -> Aider -> save git results -> checks
#           -> app + seed -> acceptance tests -> append row to results.csv -> clean up
#
# The commands are the ones validated in the manual test runs
# (pilot/results/raw/manual-test-1_*, manual-test-2_*).
#
# Usage (from the repository root, in Git Bash):
#   scripts/run_batch.sh --block 1              # all runs of block 1
#   scripts/run_batch.sh --run 04               # a single run
#   scripts/run_batch.sh --block 1 --dry-run    # only print what would be done
#   scripts/run_batch.sh --block 1 --push       # also push each run branch to origin
#
# Options:
#   --study <name>   folder of the study (default: pilot)
#   --block <n>      only runs of this block
#   --run <id>       only this run_id
#   --dry-run        print the Aider command per run, change nothing
#   --push           push the run branch of To-Dotchi after each run
#
# Runs whose run_id is already in <study>/results/results.csv are skipped,
# so an interrupted batch can simply be started again.

set -uo pipefail

# ---------------------------------------------------------------------------
# Settings
# ---------------------------------------------------------------------------
STUDY=pilot
BLOCK=""
ONLY_RUN=""
DRY_RUN=0
PUSH=0

AIDER_TIMEOUT=${AIDER_TIMEOUT:-900}     # max. seconds per agent run (15 min)
APP_START_TIMEOUT=${APP_START_TIMEOUT:-300}

TODOTCHI=to-dotchi-bachelor
COMPOSE=(docker compose -f "$TODOTCHI/docker-compose.yml")
STRUCTURE_DOC=shared-context/project-structure.md
K3_LIST=shared-context/k3-files.txt

# Which checks belong to which task ("Done when" in task.md)
#   backend  -> ./mvnw test
#   frontend -> npm ci, npm run build, npm run lint
declare -A CHECKS=(
  [P01]="frontend"
  [P02]="backend"
  [P03]="backend frontend"
  [T01]="frontend"
  [T02]="frontend"
  [T03]="backend"
  [T04]="backend"
  [T05]="backend"
  [T06]="backend"
  [T07]="backend frontend"
  [T08]="backend frontend"
  [T09]="backend"
  [T10]="backend"
)

# Max. acceptance score per task (same values as in run_acceptance.sh).
# Used to record score 0 when the app does not start (e.g. compile error).
declare -A MAX_SCORE=(
  [P01]=5
  [P02]=6
  [P03]=7
  [T01]=4
  [T02]=7
  [T03]=7
  [T04]=12
  [T05]=4
  [T06]=9
  [T07]=3
  [T08]=9
  [T09]=4
  [T10]=5
)

while [[ $# -gt 0 ]]; do
  case $1 in
    --study)   STUDY=$2; shift 2 ;;
    --block)   BLOCK=$2; shift 2 ;;
    --run)     ONLY_RUN=$2; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --push)    PUSH=1; shift ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

ROOT=$(pwd)
RUN_ORDER=$STUDY/run-order.csv
RESULTS_CSV=$STUDY/results/results.csv
RAW_DIR=$STUDY/results/raw
TASKS_DIR=$STUDY/tasks

export PYTHONUTF8=1                       # UTF-8 output of Aider on Windows

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
log() { echo "[$(date +%H:%M:%S)] $*"; }

fail_precondition() { echo "ERROR: $*" >&2; exit 1; }

# Reads a context file (# --file / # --read sections) and fills AIDER_FILES
read_context_file() {
  local file=$1 section=""
  AIDER_FILES=()
  READ_ONLY_FILES=()
  while IFS= read -r line || [[ -n $line ]]; do
    line=${line%$'\r'}
    case $line in
      "# --file"*) section=file ;;
      "# --read"*) section=read ;;
      ""|"#"*)     ;;
      *) [[ -n $section ]] && AIDER_FILES+=("--$section" "$line")
         [[ $section == read ]] && READ_ONLY_FILES+=("$line") ;;
    esac
  done < "$file"
}

run_in_results() {               # is run_id already in results.csv?
  [[ -f $RESULTS_CSV ]] && cut -d, -f1 "$RESULTS_CSV" | tr -d '\r' | grep -qx "$1"
}

wait_for_app() {
  local waited=0 restarted=0
  until "${COMPOSE[@]}" logs app 2>&1 | grep -q "Started DemoApplication"; do
    sleep 5; waited=$((waited + 5))
    if (( waited >= APP_START_TIMEOUT )); then return 1; fi
    # app container has exited
    if [[ -z $("${COMPOSE[@]}" ps -q --status running app 2>/dev/null) ]] && (( waited > 30 )); then
      # the app started before the database was ready (race on first start): restart the app once
      if (( ! restarted )) && "${COMPOSE[@]}" logs app 2>&1 | grep -q "Connection to db:5432 refused"; then
        log "App started before the database was ready, restarting the app once"
        "${COMPOSE[@]}" up -d app > /dev/null 2>&1
        restarted=1; waited=0
        continue
      fi
      return 1   # e.g. compile error -> app did not start
    fi
  done
}

# Starts database and app for a run. If the task has <study>/acceptance/<task>/prepare_db.sh (T06),
# the database is prepared first (old schema + seed + migration script); the seed is then not loaded again.
start_app() {
  "${COMPOSE[@]}" down -v > /dev/null 2>&1
  if [[ -f $PREPARE_DB ]]; then
    if ! bash "$PREPARE_DB" "$OUT" > "$OUT/prepare-db.txt" 2>&1; then
      echo "prepare_db.sh failed (see prepare-db.txt)" > "$OUT/docker-up.txt"
      return 1
    fi
  fi
  "${COMPOSE[@]}" up --build -d > "$OUT/docker-up.txt" 2>&1
}

cleanup_run() {
  "${COMPOSE[@]}" down -v >/dev/null 2>&1
  git -C "$TODOTCHI" reset --hard -q
  git -C "$TODOTCHI" clean -fdq          # removes untracked files, not ignored ones
  git -C "$TODOTCHI" checkout -q main
}

# ---------------------------------------------------------------------------
# Preconditions
# ---------------------------------------------------------------------------
[[ -f $RUN_ORDER ]]         || fail_precondition "$RUN_ORDER not found (run from the repository root)"
[[ -f $K3_LIST ]] || fail_precondition "$K3_LIST not found"
[[ -f .env ]]               || fail_precondition ".env with the SAIA key not found"
[[ -f config/.aider.conf.yml ]] || fail_precondition "config/.aider.conf.yml not found"
[[ -f $STRUCTURE_DOC ]]     || fail_precondition "$STRUCTURE_DOC not found"
command -v aider >/dev/null || fail_precondition "aider not found"
git -C "$TODOTCHI" rev-parse -q --verify baseline >/dev/null || fail_precondition "tag baseline missing in $TODOTCHI"
if [[ $DRY_RUN == 0 ]]; then
  [[ -z $(git -C "$TODOTCHI" status --porcelain) ]] || fail_precondition "$TODOTCHI has uncommitted changes"
  docker info >/dev/null 2>&1 || fail_precondition "Docker is not running"
  # Passwords for the Cypress UI checks (not committed)
  if [[ -f $STUDY/acceptance/.env ]]; then set -a; source "$STUDY/acceptance/.env"; set +a; fi
fi

mkdir -p "$RAW_DIR"
BATCH_LOG=$STUDY/results/batch_$(date +%Y%m%d_%H%M%S).log
[[ $DRY_RUN == 1 ]] && BATCH_LOG=/dev/null

# ---------------------------------------------------------------------------
# Runs
# ---------------------------------------------------------------------------
{
log "Batch start: study=$STUDY block=${BLOCK:-all} run=${ONLY_RUN:-all} dry_run=$DRY_RUN"

# read all rows first, so commands inside the loop cannot consume the CSV
mapfile -t ROWS < <(tail -n +2 "$RUN_ORDER" | tr -d '\r' | grep -v '^$')

for row in "${ROWS[@]}"; do
  IFS=, read -r RUN_ID TASK CONTEXT MODEL REP RUN_BLOCK BRANCH <<< "$row"

  [[ -n $BLOCK    && $RUN_BLOCK != "$BLOCK" ]] && continue
  [[ -n $ONLY_RUN && $RUN_ID != "$ONLY_RUN" ]] && continue

  if run_in_results "$RUN_ID"; then
    log "Run $RUN_ID: already in $RESULTS_CSV, skipped"; continue
  fi

  TASK_DIR=$(ls -d "$TASKS_DIR/$TASK"-*/ 2>/dev/null | head -1)
  TASK_DIR=${TASK_DIR%/}
  CONTEXT_FILE=$TASK_DIR/context-K1.txt
  OUT=$ROOT/$RAW_DIR/${RUN_ID}_${TASK}_${CONTEXT}_${MODEL}_r${REP}

  if [[ -z $TASK_DIR || ! -f $TASK_DIR/task.md || ! -f $CONTEXT_FILE ]]; then
    log "Run $RUN_ID: task.md or $CONTEXT_FILE missing, skipped"; continue
  fi

  read_context_file "$CONTEXT_FILE"            # K1: relevant files
  if [[ ${#AIDER_FILES[@]} -eq 0 ]]; then        # T09: no --file entries (only a new file), --read only
    log "Run $RUN_ID: no entries in $CONTEXT_FILE, skipped"; continue
  fi
  case $CONTEXT in
    K1) ;;
    K2) AIDER_FILES+=(--read "../$STRUCTURE_DOC") ;;
    K3) AIDER_FILES+=(--read "../$STRUCTURE_DOC")
        while IFS= read -r f || [[ -n $f ]]; do
          f=${f%$'\r'}; [[ -z $f ]] && continue
          tr -d '\r' < "$CONTEXT_FILE" | grep -qxF -- "$f" && continue   # already in K1
          AIDER_FILES+=(--read "$f"); READ_ONLY_FILES+=("$f")
        done < "$K3_LIST" ;;
    *)  log "Run $RUN_ID: unknown context '$CONTEXT', skipped"; continue ;;
  esac

  AIDER_CMD=(aider --config ../config/.aider.conf.yml --env-file ../.env
    --model "openai/$MODEL" --weak-model "openai/$MODEL"
    "${AIDER_FILES[@]}"
    --message-file "../$TASK_DIR/task.md"
    --chat-history-file "$OUT/chat.md"
    --input-history-file "$OUT/input-history.txt"
    --llm-history-file "$OUT/llm-history.txt"
    --analytics-log "$OUT/analytics.jsonl")

  log "=== Run $RUN_ID: $TASK $CONTEXT $MODEL r$REP -> $BRANCH"

  if [[ $DRY_RUN == 1 ]]; then
    printf '  %q' "${AIDER_CMD[@]}"; echo; echo "  checks: ${CHECKS[$TASK]:-none}"
    continue
  fi

  if git -C "$TODOTCHI" rev-parse -q --verify "refs/heads/$BRANCH" >/dev/null; then
    log "Run $RUN_ID: branch $BRANCH already exists, skipped (delete it to repeat the run)"; continue
  fi
  mkdir -p "$OUT"

  # --- 1. Agent run --------------------------------------------------------
  if ! git -C "$TODOTCHI" checkout -q -b "$BRANCH" baseline; then
    log "Run $RUN_ID: could not create branch $BRANCH, skipped"; continue
  fi
  date -Iseconds > "$OUT/start.txt"
  ( cd "$TODOTCHI" && timeout "$AIDER_TIMEOUT" "${AIDER_CMD[@]}" < /dev/null ) > "$OUT/console.txt" 2>&1
  echo $? > "$OUT/aider.exit"
  date -Iseconds > "$OUT/end.txt"
  [[ $(cat "$OUT/aider.exit") == 124 ]] && echo "aider timeout after ${AIDER_TIMEOUT}s" >> "$OUT/notes.txt"
  log "Agent finished (exit $(cat "$OUT/aider.exit"))"

  # --- 2. Save git results -------------------------------------------------
  git -C "$TODOTCHI" log --oneline baseline..HEAD      > "$OUT/commits.txt"
  git -C "$TODOTCHI" diff --name-only baseline..HEAD   > "$OUT/files-changed.txt"
  git -C "$TODOTCHI" diff baseline..HEAD               > "$OUT/diff.patch"
  git -C "$TODOTCHI" status --porcelain                > "$OUT/uncommitted.txt"
  git -C "$TODOTCHI" diff                              > "$OUT/uncommitted.patch"
  [[ -s $OUT/uncommitted.txt ]] && echo "uncommitted changes left by the agent (see uncommitted.txt)" >> "$OUT/notes.txt"

  # files passed as --read that the agent edited anyway (Aider adds them on request because of yes-always)
  for f in "${READ_ONLY_FILES[@]}"; do
    grep -qxF "$f" "$OUT/files-changed.txt" && echo "read-only file edited: $f" >> "$OUT/notes.txt"
  done

  # --- 3. Checks (exit code written directly after each command) -----------
  if [[ " ${CHECKS[$TASK]:-} " == *" backend "* ]]; then
    log "Check: ./mvnw test"
    ( cd "$TODOTCHI/to-dotchi-backend" && ./mvnw test ) > "$OUT/backend-test.txt" 2>&1; echo $? > "$OUT/backend-test.exit"
  fi
  if [[ " ${CHECKS[$TASK]:-} " == *" frontend "* ]]; then
    log "Check: npm ci / build / lint"
    ( cd "$TODOTCHI/to-dotchi-frontend" && npm ci ) > "$OUT/frontend-install.txt" 2>&1; echo $? > "$OUT/frontend-install.exit"
    ( cd "$TODOTCHI/to-dotchi-frontend" && npm run build ) > "$OUT/frontend-build.txt" 2>&1; echo $? > "$OUT/frontend-build.exit"
    ( cd "$TODOTCHI/to-dotchi-frontend" && npm run lint ) > "$OUT/frontend-lint.txt" 2>&1; echo $? > "$OUT/frontend-lint.exit"
  fi

  # --- 4. App + seed -------------------------------------------------------
  log "Starting app"
  INFRA_ERROR=0
    PREPARE_DB=$STUDY/acceptance/$TASK/prepare_db.sh
    if ! start_app && ! grep -q "did not complete successfully" "$OUT/docker-up.txt"; then
      # Docker failed, but not in a build step of the code -> environment problem, retry once
      log "Docker error not caused by the code, retrying once"
      mv "$OUT/docker-up.txt" "$OUT/docker-up-attempt1.txt"
      if ! start_app && ! grep -q "did not complete successfully" "$OUT/docker-up.txt"; then
        INFRA_ERROR=1
      fi
    fi

  if (( INFRA_ERROR )); then
    echo "infrastructure error: docker compose up failed twice (see docker-up.txt), run must be repeated" >> "$OUT/notes.txt"
    printf '{"task": "%s", "score": null, "max_score": %s, "passed_criteria": [], "failed_criteria": [], "infrastructure_error": true}\n' \
      "$TASK" "${MAX_SCORE[$TASK]:-0}" > "$OUT/acceptance.json"
    log "Infrastructure error, run not scored"
  elif wait_for_app; then
    if [[ ! -f $PREPARE_DB ]]; then   # T06: seed already loaded by prepare_db.sh (old schema)
      "${COMPOSE[@]}" cp seed-data/seed.sql db:/tmp/seed.sql > /dev/null
      MSYS_NO_PATHCONV=1 "${COMPOSE[@]}" exec -T db psql -U postgres -d postgres -f /tmp/seed.sql > "$OUT/seed.txt" 2>&1
    fi

    # --- 5. Acceptance tests -----------------------------------------------
    log "Acceptance tests"
    bash "$STUDY/acceptance/run_acceptance.sh" "$TASK" "$OUT" > "$OUT/acceptance.txt" 2>&1
    log "$(grep '^SCORE' "$OUT/acceptance.txt")"
  else
    # the task is not fulfilled if the app does not start: score 0 instead of NA
    echo "app did not start, acceptance score set to 0" >> "$OUT/notes.txt"
    printf '{"task": "%s", "score": 0, "max_score": %s, "passed_criteria": [], "failed_criteria": [], "infrastructure_error": false}\n' \
      "$TASK" "${MAX_SCORE[$TASK]:-0}" > "$OUT/acceptance.json"
    log "App did not start, acceptance score set to 0"
  fi
  "${COMPOSE[@]}" logs app > "$OUT/app.log" 2>&1

  # --- 6. Result row ---------------------------------------------------------
  bash scripts/utils/append_result.sh "$RESULTS_CSV" "$OUT" \
    "$RUN_ID" "$TASK" "$CONTEXT" "$MODEL" "$REP" "$BRANCH"

  # --- 7. Push + clean up --------------------------------------------------
  if [[ $PUSH == 1 ]]; then
    git -C "$TODOTCHI" push -q origin "$BRANCH" && log "Pushed $BRANCH"
  fi
  cleanup_run
  log "Run $RUN_ID done"
done

log "Batch end"
} 2>&1 | tee "$BATCH_LOG"
