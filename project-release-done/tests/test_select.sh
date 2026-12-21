#!/usr/bin/env bash
# Checks select.jq against a fixture. Prints SELECT OK on success.
set -eo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
run() { jq -c --arg repo noir-desktop/noir-shell --argjson refs "$1" -f "$HERE/../select.jq" "$HERE/items.json" | jq -r '[.[].number] | join(",")'; }
check() { [ "$1" = "$2" ] || { echo "FAIL: got $1, want $2" >&2; exit 1; }; }
# 1 Release, 9 open in Review, 2 and 3 closed, 7 closed with no Status; 4 open in Implement stays.
check "$(run '[]')" "1,2,3,7,9"
# a commit closing #4 pulls the open Implement item in; #5 is already Done and stays out.
check "$(run '[4,5]')" "1,2,3,4,7,9"
echo "SELECT OK"
