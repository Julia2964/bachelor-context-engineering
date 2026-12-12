#!/usr/bin/env bash
# T06 DB-C: prepares the database BEFORE the app with the code to be tested is started.
#   1. start only the database container
#   2. create the tables in the schema of baseline (baseline-schema.sql, with column todo.mail)
#   3. load seed-data/seed.sql (old data with mail)
#   4. run the migration script of the checked-out code, if it exists
#      (to-dotchi-backend/src/main/resources/db/migrate-todo-account.sql, path given in task.md)
# Afterwards the caller starts the app (docker compose up --build -d); the seed must NOT be loaded again.
#
# Usage (from the repository root): bash main/acceptance/T06/prepare_db.sh <output_dir>
# Used by scripts/run_batch.sh and for the validation against baseline / reference solution.
#
# Output in <output_dir>: migration.exit (0 = ok, other = psql error, "missing" = no script),
#                         migration.txt (psql output), migration.sql (copy of the script)
# Exit codes: 0 = database prepared (independent of the migration result), 2 = infrastructure error

set -uo pipefail

OUT=${1:-.}
mkdir -p "$OUT"
ACC_DIR=$(cd "$(dirname "$0")" && pwd)
TODOTCHI=to-dotchi-bachelor
COMPOSE=(docker compose -f "$TODOTCHI/docker-compose.yml")
MIGRATION=$TODOTCHI/to-dotchi-backend/src/main/resources/db/migrate-todo-account.sql

run_sql() {   # run_sql <file>: runs an SQL file, stops at the first error
  "${COMPOSE[@]}" exec -T db psql -U postgres -d postgres -v ON_ERROR_STOP=1 -q < "$1"
}

echo "-- start database"
"${COMPOSE[@]}" up -d db || exit 2
for _ in $(seq 1 60); do
  "${COMPOSE[@]}" exec -T db pg_isready -U postgres -q && break
  sleep 2
done
"${COMPOSE[@]}" exec -T db pg_isready -U postgres -q || { echo "database not ready"; exit 2; }

echo "-- baseline schema"
run_sql "$ACC_DIR/baseline-schema.sql" || { echo "baseline schema failed"; exit 2; }

echo "-- seed"
run_sql seed-data/seed.sql || { echo "seed failed"; exit 2; }

if [[ -f $MIGRATION ]]; then
  echo "-- migration script of the code under test"
  cp "$MIGRATION" "$OUT/migration.sql"
  run_sql "$MIGRATION" > "$OUT/migration.txt" 2>&1
  RC=$?
  echo "$RC" > "$OUT/migration.exit"
  cat "$OUT/migration.txt"
  [[ $RC == 0 ]] || echo "migration script failed (exit $RC), see migration.txt" >> "$OUT/notes.txt"
else
  echo "-- no migration script found ($MIGRATION)"
  echo missing > "$OUT/migration.exit"
  echo "migration script missing" >> "$OUT/notes.txt"
fi
exit 0
