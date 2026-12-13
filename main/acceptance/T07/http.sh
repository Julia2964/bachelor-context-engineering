#!/usr/bin/env bash
# T07 CO-S: Fix to-do history bug (criteria 1–3, HTTP + static check)
# Sourced by run_acceptance.sh (helpers from lib/common.sh and ROOT_DIR are available).
#
# Criteria 1 and 2 check the backend (GET /api/todos/done per user, seed: A 8 done, B 2 done).
# Criterion 3 is a static check of the frontend source in the checked-out To-Dotchi branch:
# in the Docker setup frontend and backend run on the same address (localhost:8080), so a relative
# URL also works there and a UI test cannot see the bug (another origin is blocked by CORS).

TOKEN_A=$(token_for "$USER_A_MAIL")
TOKEN_B=$(token_for "$USER_B_MAIL")

# --- C1: A sees only own done to-dos ----------------------------------------
http_request GET "$API/api/todos/done" "$TOKEN_A"
check 1 http "GET /api/todos/done as A returns only A's 8 done to-dos" \
  bash -c '[[ $0 == 200 ]] && jq -e "length == 8 and all(.[]; .title != \"Fenster putzen\" and (.title | startswith(\"Arzttermin\") | not))" <<<"$1" >/dev/null' \
  "$HTTP_STATUS" "$HTTP_BODY"

# --- C2: B sees only own done to-dos ----------------------------------------
http_request GET "$API/api/todos/done" "$TOKEN_B"
check 2 http "GET /api/todos/done as B returns only B's 2 done to-dos" \
  bash -c '[[ $0 == 200 ]] && jq -e "length == 2 and ((map(.title) | sort) == [\"Arzttermin vereinbaren\", \"Fenster putzen\"])" <<<"$1" >/dev/null' \
  "$HTTP_STATUS" "$HTTP_BODY"

# --- C3: the history request does not use a relative URL ---------------------
# All lines in the frontend source that contain "/api/todos/done":
# - at least one must exist (the history still loads its data from the endpoint)
# - none may be a relative URL: the path directly after a quote or backtick, without a base URL
#   (env / BASE / base / API_URL / apiUrl) on the same line
FRONTEND_SRC="$ROOT_DIR/to-dotchi-bachelor/to-dotchi-frontend/src"
# (line content only, without the file path, so the path cannot match "env" / "base")
DONE_LINES=$(grep -rh --include='*.ts' --include='*.tsx' '/api/todos/done' "$FRONTEND_SRC" 2>/dev/null | strip_cr)
RELATIVE=$(grep -E "['\"\`]/api/todos/done" <<<"$DONE_LINES" | grep -Ev 'env|BASE|base|API_URL|apiUrl' )
echo "     files with /api/todos/done:"
grep -rl --include='*.ts' --include='*.tsx' '/api/todos/done' "$FRONTEND_SRC" 2>/dev/null | strip_cr | sed 's/^/       /'
echo "     lines:"; sed 's/^/       /' <<<"${DONE_LINES:-(none)}"
[[ -n $RELATIVE ]] && { echo "     relative URL:"; sed 's/^/       /' <<<"$RELATIVE"; }
check 3 static "frontend requests /api/todos/done with the base URL (no relative URL)" \
  test -n "$DONE_LINES" -a -z "$RELATIVE"
