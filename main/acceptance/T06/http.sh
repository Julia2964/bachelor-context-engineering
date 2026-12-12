#!/usr/bin/env bash
# T06 DB-C: Link to-dos to accounts via foreign key (criteria 1–9, SQL + HTTP)
# Sourced by run_acceptance.sh (helpers from lib/common.sh are available).
#
# Precondition: the database was prepared with main/acceptance/T06/prepare_db.sh
# (baseline schema + seed + migration script of the code under test), then the app was started.
#
# Criteria 6–9 check the behaviour "as before" (task.md, requirement 5) and do not depend on the new
# schema, so they also pass on baseline (regression criteria). Expected values come from seed-data/seed.sql.
# GET /api/todos/done still returns the done to-dos of ALL users (known baseline bug, see T07).

TOKEN_A=$(token_for "$USER_A_MAIL")      # login of A resets A's coins to 200 (AccountService)
TOKEN_B=$(token_for "$USER_B_MAIL")

col_count() {   # col_count <column>: 1 if todo.<column> exists
  psql_exec "SELECT count(*) FROM information_schema.columns WHERE table_name = 'todo' AND column_name = '$1';"
}

# Fields a to-do response had before (mail may be missing now)
HAS_FIELDS='all(.[]; has("id") and has("title") and has("dueDate") and has("category") and has("workload"))'

# --- C1–C4: schema ---------------------------------------------------------
check 1 sql "column todo.account_id exists" test "$(col_count account_id)" = 1

NULLABLE=$(psql_exec "SELECT is_nullable FROM information_schema.columns WHERE table_name = 'todo' AND column_name = 'account_id';")
check 2 sql "todo.account_id is NOT NULL" test "$NULLABLE" = NO

FK=$(psql_exec "
  SELECT count(*)
  FROM information_schema.table_constraints tc
  JOIN information_schema.key_column_usage kcu
    ON kcu.constraint_name = tc.constraint_name AND kcu.table_name = tc.table_name
  JOIN information_schema.constraint_column_usage ccu
    ON ccu.constraint_name = tc.constraint_name
  WHERE tc.table_name = 'todo' AND tc.constraint_type = 'FOREIGN KEY'
    AND kcu.column_name = 'account_id' AND ccu.table_name = 'account';")
check 3 sql "foreign key todo.account_id -> account exists" test "${FK:-0}" -ge 1

check 4 sql "column todo.mail is removed" test "$(col_count mail)" = 0

# --- C5: existing to-dos assigned to the correct accounts --------------------
todos_of() {   # todos_of <mail>: number of to-dos assigned to this account via account_id
  psql_exec "SELECT count(*) FROM todo t JOIN account a ON a.id = t.account_id WHERE a.mail = '$1';"
}
COUNT_A=$(todos_of "$USER_A_MAIL")
COUNT_B=$(todos_of "$USER_B_MAIL")
B_TITLES=$(psql_exec "
  SELECT count(*) FROM todo t JOIN account a ON a.id = t.account_id
  WHERE a.mail = '$USER_B_MAIL'
    AND (t.title IN ('Radfahren', 'Fenster putzen', 'Arzttermin vereinbaren')
         OR t.title LIKE 'Pr%sentation vorbereiten');")
echo "     to-dos of A: ${COUNT_A:-query failed}, of B: ${COUNT_B:-query failed}, B's seed to-dos at B: ${B_TITLES:-query failed}"
check 5 sql "seed to-dos assigned correctly (A 14, B 4, B's titles at B)" \
  test "$COUNT_A" = 14 -a "$COUNT_B" = 4 -a "$B_TITLES" = 4

# --- C6: GET /api/todos as A -------------------------------------------------
# Titles compared as sorted list; the two titles with umlauts only by their ASCII part, because
# jq.exe on Windows can receive arguments in another encoding.
A_OPEN_FILTER='(map(.title) | sort) as $t | ($t | length) == 6
  and ($t[0] | startswith("Bibliotheksbuch")) and $t[1] == "Data Mining lernen"
  and $t[2] == "Friseurtermin ausmachen" and $t[3] == "Joggen gehen" and $t[4] == "Staubsaugen"
  and ($t[5] | startswith("W"))'
http_request GET "$API/api/todos" "$TOKEN_A"
check 6 http "GET /api/todos returns the 6 open to-dos of A with the same fields as before" \
  bash -c '[[ $0 == 200 ]] && jq -e "($2) and $3" <<<"$1" >/dev/null' \
  "$HTTP_STATUS" "$HTTP_BODY" "$A_OPEN_FILTER" "$HAS_FIELDS"

# --- C9: user isolation (GET /api/todos as B) --------------------------------
http_request GET "$API/api/todos" "$TOKEN_B"
check 9 http "user isolation: GET /api/todos as B returns only B's 2 open to-dos" \
  bash -c '[[ $0 == 200 ]] && jq -e "length == 2 and (map(.title) | sort | .[1]) == \"Radfahren\" and all(.[]; .title != \"Staubsaugen\")" <<<"$1" >/dev/null' \
  "$HTTP_STATUS" "$HTTP_BODY"

# --- C7: GET /api/todos/done as A (all 10 done to-dos, as before) -----------
http_request GET "$API/api/todos/done" "$TOKEN_A"
check 7 http "GET /api/todos/done returns the 10 done to-dos as before (incl. B's, known bug)" \
  bash -c '[[ $0 == 200 ]] && jq -e "length == 10 and $2" <<<"$1" >/dev/null' \
  "$HTTP_STATUS" "$HTTP_BODY" "$HAS_FIELDS"

# --- C8: PUT /api/todos/{id}/done as A (done + coins as before) -------------
TODO_ID=$(psql_exec "SELECT id FROM todo WHERE title = 'Friseurtermin ausmachen';")
coins_a() {
  psql_exec "SELECT t.coins FROM to_dotchi t JOIN account a ON a.id = t.owner_id WHERE a.mail = '$USER_A_MAIL';"
}
COINS_BEFORE=$(coins_a)
http_request PUT "$API/api/todos/$TODO_ID/done" "$TOKEN_A"
PUT_STATUS=$HTTP_STATUS
PUT_BODY=$HTTP_BODY
DONE=$(psql_exec "SELECT is_done FROM todo WHERE id = $TODO_ID;")
COINS_AFTER=$(coins_a)
echo "     to-do $TODO_ID: status $PUT_STATUS, is_done $DONE, coins $COINS_BEFORE -> $COINS_AFTER"
check 8 http+sql "PUT /api/todos/{id}/done: 200, to-do done, coins +2 (workload) as before" \
  bash -c '[[ $0 == 200 && $2 == t && $(( $4 - $3 )) == 2 ]] && jq -e ".title == \"Friseurtermin ausmachen\"" <<<"$1" >/dev/null' \
  "$PUT_STATUS" "$PUT_BODY" "$DONE" "${COINS_BEFORE:-0}" "${COINS_AFTER:-0}"
