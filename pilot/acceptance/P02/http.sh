#!/usr/bin/env bash
# P02 BE-S: Filter shop items by category
# Sourced by run_acceptance.sh (helpers from lib/common.sh are available).

TOKEN=$(token_for "$USER_A_MAIL")
BASE="$API/api/shop/item"

only_category() { # <category> <expected_count>
  status_is 200 &&
    jq -e --arg c "$1" --argjson n "$2" 'length == $n and all(.[]; .category == $c)' <<<"$HTTP_BODY"
}

all_items() {
  status_is 200 && jq -e 'length == 17' <<<"$HTTP_BODY"
}

json_error_names_value() {
  jq -e 'type == "object"' <<<"$HTTP_BODY" && grep -q 'pizza' <<<"$HTTP_BODY"
}

format_unchanged() {
  jq -e 'length > 0 and all(.[]; (keys | sort) == ["category", "description", "id", "image", "price"])' <<<"$ALL_BODY"
}

http_request GET "$BASE?category=food" "$TOKEN"
check 1 http "?category=food returns 200 and only the 3 food items" only_category food 3

http_request GET "$BASE?category=hat" "$TOKEN"
check 2 http "?category=hat returns 200 and only the 2 hats" only_category hat 2

http_request GET "$BASE" "$TOKEN"
ALL_BODY=$HTTP_BODY
check 3 http "no parameter returns 200 and all 17 items" all_items

http_request GET "$BASE?category=pizza" "$TOKEN"
check 4 http "?category=pizza returns 400" status_is 400
check 5 http "error response is JSON and names the invalid value" json_error_names_value

check 6 http "item format unchanged (id, category, description, image, price)" format_unchanged
