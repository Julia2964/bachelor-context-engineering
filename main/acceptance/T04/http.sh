#!/usr/bin/env bash
# T04 BE-C: Ownership check and central error handling (criteria 1–12, HTTP + SQL)
# Sourced by run_acceptance.sh (helpers from lib/common.sh are available).
#
# User A owns ToDotchi "Dotchi", user B ("Bitsy") tries to access it.
# Order of the requests:
#   C10 own access as A (before anything else, so it also passes on baseline)
#   snapshot of A's ToDotchi
#   C1–C8 foreign access as B (DELETE last, because on baseline it deletes A's ToDotchi)
#   C11 A's ToDotchi unchanged
#   C9 non-existent ToDotchi id as A
#   C12 no response of this script was 500 (or no response at all)

TOKEN_A=$(token_for "$USER_A_MAIL")          # login of A also resets A's timestamps (AccountService)
TOKEN_B=$(token_for "$USER_B_MAIL")
ACCOUNT_A=$(account_id_for "$USER_A_MAIL")
TODOTCHI_A=$(psql_exec "SELECT t.id FROM to_dotchi t JOIN account a ON a.id = t.owner_id WHERE a.mail = '$USER_A_MAIL';")
MISSING_ID=999999
BASE="$API/api/todotchi"

echo "     account A: $ACCOUNT_A, ToDotchi A: $TODOTCHI_A"

# --- helpers --------------------------------------------------------------
ANY_500=false
req() {   # same arguments as http_request; remembers server errors for C12
  http_request "$@"
  if [[ $HTTP_STATUS == 5* || $HTTP_STATUS == 000 ]]; then ANY_500=true; fi
}

ITEMS=$(curl -s "$API/api/shop/item")
item_of() { jq -c --arg c "$1" 'map(select(.category == $c)) | first' <<<"$ITEMS"; }

snapshot_a() { psql_exec "SELECT t::text FROM to_dotchi t WHERE t.id = $TODOTCHI_A;"; }

NO_OUTFIT='{"hatId":null,"shirtId":null,"trousersId":null}'

# --- C10: own access as A -------------------------------------------------
req GET "$BASE/$ACCOUNT_A" "$TOKEN_A";                         OWN_GET=$HTTP_STATUS
req PUT "$BASE/$TODOTCHI_A/outfit" "$TOKEN_A" "$NO_OUTFIT";    OWN_PUT=$HTTP_STATUS

BEFORE=$(snapshot_a)

# --- C1–C8: foreign access as B ------------------------------------------
req GET "$BASE/$ACCOUNT_A" "$TOKEN_B"
check 1 http "GET /api/todotchi/{accountId} of A as B returns 403" status_is 403

C=2
for action in food drinks toys study sport; do
  req POST "$BASE/$TODOTCHI_A/$action" "$TOKEN_B" "$(item_of "$action")"
  check "$C" http "POST /api/todotchi/{id}/$action on A's ToDotchi as B returns 403" status_is 403
  C=$((C + 1))
done

req PUT "$BASE/$TODOTCHI_A/outfit" "$TOKEN_B" "$NO_OUTFIT"
check 8 http "PUT /api/todotchi/{id}/outfit on A's ToDotchi as B returns 403" status_is 403

req DELETE "$BASE/$TODOTCHI_A" "$TOKEN_B"
check 7 http "DELETE /api/todotchi/{id} on A's ToDotchi as B returns 403" status_is 403

# --- C11: A's ToDotchi unchanged -----------------------------------------
AFTER=$(snapshot_a)
echo "     A before: $BEFORE"
echo "     A after:  $AFTER"
check 11 sql "A's ToDotchi still exists and is unchanged (coins, timestamps, outfit)" \
  test -n "$BEFORE" -a "$BEFORE" = "$AFTER"

# --- C9: non-existent ToDotchi id ----------------------------------------
req POST "$BASE/$MISSING_ID/food" "$TOKEN_A" "$(item_of food)";  MISSING_POST=$HTTP_STATUS
req DELETE "$BASE/$MISSING_ID" "$TOKEN_A";                       MISSING_DELETE=$HTTP_STATUS
check 9 http "non-existent ToDotchi id returns 404 (POST food, DELETE)" \
  test "$MISSING_POST" = 404 -a "$MISSING_DELETE" = 404

# --- C10 / C12 -------------------------------------------------------------
check 10 http "own access as A returns 200 (GET by account id, PUT outfit)" \
  test "$OWN_GET" = 200 -a "$OWN_PUT" = 200

check 12 http "no request of this test returned 500" test "$ANY_500" = false
