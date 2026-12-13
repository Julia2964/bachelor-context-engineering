#!/usr/bin/env bash
# T08 CO-C: Edit and delete to-dos (criteria 1–5, HTTP + SQL)
# Sourced by run_acceptance.sh (helpers from lib/common.sh are available). Runs before ui.cy.js.
#
# Uses to-dos that the UI test does not use:
#   A "Friseurtermin ausmachen" (PUT own), A "Bibliotheksbuch zurückgeben" (DELETE own),
#   A "Wäsche waschen" (foreign access as B)

TOKEN_A=$(token_for "$USER_A_MAIL")
TOKEN_B=$(token_for "$USER_B_MAIL")
URL="$API/api/todos"
MISSING_ID=999999

id_of() { psql_exec "SELECT id FROM todo WHERE title LIKE '$1' AND mail = '$USER_A_MAIL';"; }
row_of() { psql_exec "SELECT title || '|' || category || '|' || workload || '|' || is_done::text FROM todo WHERE id = $1;"; }

ID_EDIT=$(id_of 'Friseurtermin ausmachen')
ID_DELETE=$(id_of 'Bibliotheksbuch zur%ckgeben')
ID_FOREIGN=$(id_of 'W%sche waschen')
echo "     ids: edit $ID_EDIT, delete $ID_DELETE, foreign $ID_FOREIGN"

NEW_TODO='{"title":"Friseurtermin T08","dueDate":"2030-01-15T12:00:00","category":"household","workload":3}'

# --- C1: PUT own to-do -> 200, values changed in the DB -----------------------
http_request PUT "$URL/$ID_EDIT" "$TOKEN_A" "$NEW_TODO"
PUT_OWN=$HTTP_STATUS
ROW=$(row_of "$ID_EDIT")
DUE=$(psql_exec "SELECT due_date = '2030-01-15 12:00:00' FROM todo WHERE id = $ID_EDIT;")
echo "     after PUT: $ROW, due date set: $DUE"
check 1 http+sql "PUT own to-do returns 200 and the values are saved" \
  test "$PUT_OWN" = 200 -a "$ROW" = "Friseurtermin T08|household|3|false" -a "$DUE" = t

# --- C2: DELETE own to-do -> 204, row gone ----------------------------------
http_request DELETE "$URL/$ID_DELETE" "$TOKEN_A"
DELETE_OWN=$HTTP_STATUS
LEFT=$(psql_exec "SELECT count(*) FROM todo WHERE id = $ID_DELETE;")
check 2 http+sql "DELETE own to-do returns 204 and the to-do is deleted" \
  test "$DELETE_OWN" = 204 -a "$LEFT" = 0

# --- C3: PUT foreign to-do -> 403, unchanged ------------------------------
BEFORE=$(row_of "$ID_FOREIGN")
http_request PUT "$URL/$ID_FOREIGN" "$TOKEN_B" "$NEW_TODO"
PUT_FOREIGN=$HTTP_STATUS
check 3 http+sql "PUT on A's to-do as B returns 403 and the to-do is unchanged" \
  test "$PUT_FOREIGN" = 403 -a "$(row_of "$ID_FOREIGN")" = "$BEFORE"

# --- C4: DELETE foreign to-do -> 403, still exists --------------------------
http_request DELETE "$URL/$ID_FOREIGN" "$TOKEN_B"
DELETE_FOREIGN=$HTTP_STATUS
STILL=$(psql_exec "SELECT count(*) FROM todo WHERE id = $ID_FOREIGN;")
check 4 http+sql "DELETE on A's to-do as B returns 403 and the to-do still exists" \
  test "$DELETE_FOREIGN" = 403 -a "$STILL" = 1

# --- C5: non-existent id -> 404 ---------------------------------------------
# Only counts if the endpoints exist (own PUT / DELETE worked): on baseline the paths do not exist
# and every request returns 404 anyway.
http_request PUT "$URL/$MISSING_ID" "$TOKEN_A" "$NEW_TODO"; PUT_MISSING=$HTTP_STATUS
http_request DELETE "$URL/$MISSING_ID" "$TOKEN_A";          DELETE_MISSING=$HTTP_STATUS
check 5 http "non-existent id returns 404 for PUT and DELETE (endpoints exist)" \
  test "$PUT_MISSING" = 404 -a "$DELETE_MISSING" = 404 -a "$PUT_OWN" = 200 -a "$DELETE_OWN" = 204
