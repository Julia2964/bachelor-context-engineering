#!/usr/bin/env bash
# P03 CO-C: Rename the ToDotchi (criteria 1–4, HTTP + SQL)
# Sourced by run_acceptance.sh (helpers from lib/common.sh are available).

TOKEN=$(token_for "$USER_A_MAIL")
ACCOUNT_ID=$(account_id_for "$USER_A_MAIL")
URL="$API/api/todotchi/$ACCOUNT_ID/name"

db_name() {
  psql_exec "SELECT t.name FROM to_dotchi t JOIN account a ON a.id = t.owner_id WHERE a.mail = '$USER_A_MAIL';"
}

put_name() {
  http_request PUT "$URL" "$TOKEN" "$(jq -cn --arg n "$1" '{name: $n}')"
}

renamed_to() { # <expected_name>
  status_is 200 && [[ $(db_name) == "$1" ]]
}

rejected_unchanged() { # <name_before>
  status_is 400 && [[ $(db_name) == "$1" ]]
}

# C1: valid name
put_name "Fox"
check 1 http+sql "valid name returns 200 and is saved" renamed_to "Fox"

# C2: name is trimmed
put_name "  Trimmed  "
check 2 http+sql "name is trimmed before saving" renamed_to "Trimmed"

# C3: empty name and name with only spaces are rejected
BEFORE=$(db_name)
put_name ""
EMPTY_OK=false; rejected_unchanged "$BEFORE" && EMPTY_OK=true
put_name "   "
SPACES_OK=false; rejected_unchanged "$BEFORE" && SPACES_OK=true
check 3 http+sql "empty / whitespace-only name returns 400, DB unchanged" \
  test "$EMPTY_OK" = true -a "$SPACES_OK" = true

# C4: 21 characters are rejected
BEFORE=$(db_name)
put_name "$(printf 'x%.0s' {1..21})"
check 4 http+sql "name with 21 characters returns 400, DB unchanged" rejected_unchanged "$BEFORE"

# Reset name for the UI checks
psql_exec "UPDATE to_dotchi SET name = 'Dotchi' WHERE owner_id = (SELECT id FROM account WHERE mail = '$USER_A_MAIL');" >/dev/null
