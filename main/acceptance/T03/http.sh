#!/usr/bin/env bash
# T03 BE-S: Validate input when creating a to-do (criteria 1–7, HTTP + SQL)
# Sourced by run_acceptance.sh (helpers from lib/common.sh are available).
#
# Criterion 7: every invalid request is answered with HTTP 400 and a JSON object that names the
# invalid field (field name anywhere in the body, case-insensitive). The status is part of the check,
# because on baseline the API answers some invalid requests with 200 and the saved to-do, which also
# contains the field name.

TOKEN=$(token_for "$USER_A_MAIL")
URL="$API/api/todos"

VALID_TITLE="T03 acceptance valid to-do"
DUE="2030-01-15T12:00:00"

# todo_body <title> <dueDate> <category> <workload>   ("-" = field is missing in the request)
todo_body() {
  jq -cn --arg t "$1" --arg d "$2" --arg c "$3" --arg w "$4" '
    {title: $t, dueDate: $d, category: $c, workload: ($w | tonumber? // $w)}
    | with_entries(select(.value != "-"))'
}

# Collects criterion 7 over all invalid requests
NAMES_FIELD=true

# post_invalid <field> <body>: sends an invalid request, sets LAST_400=true/false
post_invalid() {
  http_request POST "$URL" "$TOKEN" "$2"
  LAST_400=false
  status_is 400 && LAST_400=true
  if ! { status_is 400 \
         && jq -e 'type == "object"' <<<"$HTTP_BODY" >/dev/null 2>&1 \
         && grep -qi "$1" <<<"$HTTP_BODY"; }; then
    NAMES_FIELD=false
    echo "     response does not name '$1': $HTTP_BODY" | head -c 300; echo
  fi
}

# C1: empty title
post_invalid title "$(todo_body "" "$DUE" household 2)"
check 1 http "empty title returns 400" test "$LAST_400" = true

# C2: title with 251 characters
post_invalid title "$(todo_body "$(printf 'x%.0s' {1..251})" "$DUE" household 2)"
check 2 http "title with 251 characters returns 400" test "$LAST_400" = true

# C3: workload outside 1–3 (0 and 4)
post_invalid workload "$(todo_body "Workload 0" "$DUE" household 0)"; W0=$LAST_400
post_invalid workload "$(todo_body "Workload 4" "$DUE" household 4)"; W4=$LAST_400
check 3 http "workload 0 and 4 return 400" test "$W0" = true -a "$W4" = true

# C4: missing dueDate
post_invalid dueDate "$(todo_body "No due date" - household 2)"
check 4 http "missing dueDate returns 400" test "$LAST_400" = true

# C5: missing category
post_invalid category "$(todo_body "No category" "$DUE" - 2)"
check 5 http "missing category returns 400" test "$LAST_400" = true

# C6: valid request returns 200 and the to-do is saved
http_request POST "$URL" "$TOKEN" "$(todo_body "$VALID_TITLE" "$DUE" household 2)"
VALID_STATUS=$HTTP_STATUS
SAVED=$(psql_exec "SELECT count(*) FROM todo WHERE title = '$VALID_TITLE';")
check 6 http+sql "valid request returns 200 and the to-do is saved" \
  test "$VALID_STATUS" = 200 -a "$SAVED" = 1

# C7: error responses are JSON and name the invalid field (all requests of C1–C5)
check 7 http "error responses are JSON with status 400 and name the invalid field" \
  test "$NAMES_FIELD" = true
