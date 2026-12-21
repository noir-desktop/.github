#!/usr/bin/env bash
# Checks select.jq against a fixture. Prints SELECT OK on success.
set -eo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
sel() { jq -c --arg repo noir-desktop/noir-shell --argjson refs "$1" -f "$HERE/../select.jq" "$HERE/items.json"; }
run() { sel "$1" | jq -r '[.[] | select(.held | not) | .number] | join(",")'; }
held() { sel "$1" | jq -r '[.[] | select(.held) | .number] | join(",")'; }
check() { [ "$1" = "$2" ] || { echo "FAIL: got $1, want $2" >&2; exit 1; }; }
# 1 Release, 9 open in Review, 2 and 3 closed, 7 closed with no Status; 4 open in Implement stays.
check "$(run '[]')" "1,2,3,7,9,11"
# a commit closing #4 pulls the open Implement item in; #5 is already Done and stays out.
check "$(run '[4,5]')" "1,2,3,4,7,9,11"
# 10 is in Review but its body still has an unticked task: held back, not moved, not closed.
check "$(held '[]')" "10"
# an explicit Closes keyword in a release commit overrides the unticked task.
check "$(run '[10]')" "1,2,3,7,9,10,11"
echo "SELECT OK"
