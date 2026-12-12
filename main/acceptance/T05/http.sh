#!/usr/bin/env bash
# T05 DB-S: Store completion time of to-dos (criteria 1–4, SQL + HTTP)
# Sourced by run_acceptance.sh (helpers from lib/common.sh are available).
#
# Times are compared in the database clock (LOCALTIMESTAMP). App and database containers both run
# in UTC; a tolerance of 10 s covers small clock differences between the containers.

TOKEN=$(token_for "$USER_A_MAIL")
TODO_TITLE="Friseurtermin ausmachen"      # open to-do of user A (seed)
TOLERANCE=10                              # seconds

column_type() {
  psql_exec "SELECT data_type FROM information_schema.columns
             WHERE table_name = 'todo' AND column_name = 'completed_at';"
}

# C1: column completed_at exists and is a date/time type
TYPE=$(column_type)
echo "     completed_at: ${TYPE:-missing}"
check 1 sql "column todo.completed_at exists (date and time)" \
  bash -c "[[ '$TYPE' == timestamp* ]]"

# C2: completed_at is null for open to-dos and for to-dos completed before (seed)
NOT_NULL=$(psql_exec "SELECT count(*) FROM todo WHERE completed_at IS NOT NULL;")
echo "     to-dos with completed_at before marking: ${NOT_NULL:-query failed}"
check 2 sql "completed_at is null for open and for already completed (seed) to-dos" \
  test "$NOT_NULL" = 0

# C3: marking a to-do as done sets completed_at
TODO_ID=$(psql_exec "SELECT id FROM todo WHERE title = '$TODO_TITLE' AND is_done = false;")
T_START=$(psql_exec "SELECT LOCALTIMESTAMP - INTERVAL '$TOLERANCE seconds';")
http_request PUT "$API/api/todos/$TODO_ID/done" "$TOKEN"
DONE_STATUS=$HTTP_STATUS
T_END=$(psql_exec "SELECT LOCALTIMESTAMP + INTERVAL '$TOLERANCE seconds';")
COMPLETED=$(psql_exec "SELECT completed_at FROM todo WHERE id = $TODO_ID;")
echo "     to-do $TODO_ID: status $DONE_STATUS, completed_at ${COMPLETED:-null}"
check 3 http+sql "PUT /api/todos/{id}/done returns 200 and sets completed_at" \
  test "$DONE_STATUS" = 200 -a -n "$COMPLETED"

# C4: the timestamp lies between request start and end
PLAUSIBLE=$(psql_exec "SELECT completed_at BETWEEN '$T_START' AND '$T_END' FROM todo WHERE id = $TODO_ID;")
echo "     window: $T_START .. $T_END -> ${PLAUSIBLE:-no result}"
check 4 sql "completed_at lies between request start and end (±${TOLERANCE} s)" \
  test "$PLAUSIBLE" = t
