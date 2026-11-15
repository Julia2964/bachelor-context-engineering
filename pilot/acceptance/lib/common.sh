#!/usr/bin/env bash
# Shared helpers for the acceptance checks. Source this file, do not execute it.
# Expects TASK and RESULT_FILE to be set by run_acceptance.sh.

API="${API_BASE_URL:-http://localhost:8080}"
COMPOSE_FILE="${COMPOSE_FILE:-to-dotchi-bachelor/docker-compose.yml}"

USER_A_MAIL="testuser@example.com"
USER_B_MAIL="testuser2@example.com"

# Windows (Git Bash): native programs like jq.exe, docker.exe and node.exe
# need Windows paths, and jq.exe ends its output lines with \r.
winpath() {
  if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else printf '%s\n' "$1"; fi
}
strip_cr() { tr -d '\r'; }

# Run one SQL statement, print the result without headers.
psql_exec() {
  docker compose -f "$COMPOSE_FILE" exec -T db \
    psql -U postgres -d postgres -tA -c "$1" | strip_cr
}

# Run an SQL file.
psql_file() {
  docker compose -f "$COMPOSE_FILE" exec -T db \
    psql -U postgres -d postgres -v ON_ERROR_STOP=1 -q < "$1"
}

# Backend login only needs the mail and returns a JWT + accountId.
login_json() {
  curl -s -X POST "$API/api/account/login" \
    -H 'Content-Type: application/json' \
    -d "$(jq -cn --arg m "$1" '{mail: $m}')"
}
token_for()      { login_json "$1" | jq -r '.token' | strip_cr; }
account_id_for() { login_json "$1" | jq -r '.accountId' | strip_cr; }

# http_request <method> <url> <token|""> [json_body]
# Sets HTTP_STATUS and HTTP_BODY.
http_request() {
  local method=$1 url=$2 token=$3 body=${4:-}
  local tmp; tmp=$(mktemp)
  local args=(-s -o "$tmp" -w '%{http_code}' -X "$method" "$url")
  [[ -n $token ]] && args+=(-H "Authorization: Bearer $token")
  [[ -n $body ]]  && args+=(-H 'Content-Type: application/json' -d "$body")
  HTTP_STATUS=$(curl "${args[@]}") || HTTP_STATUS=000
  HTTP_BODY=$(cat "$tmp")
  rm -f "$tmp"
  echo "     $method ${url#"$API"} -> $HTTP_STATUS"
}

status_is() { [[ $HTTP_STATUS == "$1" ]]; }

# record <criterion> <true|false> <check_type> <description>
# Appends one JSON line per criterion to RESULT_FILE.
record() {
  jq -cn --arg task "$TASK" --argjson c "$1" --argjson p "$2" \
         --arg check "$3" --arg d "$4" \
    '{task: $task, criterion: $c, passed: $p, check: $check, description: $d}' | strip_cr >> "$RESULT_FILE"
  if [[ $2 == true ]]; then echo "  [PASS] C$1 $4"; else echo "  [FAIL] C$1 $4"; fi
}

# check <criterion> <check_type> <description> <command...>
# Runs the command; exit code 0 = criterion passed.
check() {
  local c=$1 type=$2 desc=$3; shift 3
  if "$@" >/dev/null 2>&1; then record "$c" true "$type" "$desc"
  else record "$c" false "$type" "$desc"; fi
}
