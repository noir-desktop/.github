# Items of the board that a release of $repo finishes. Input: the project item nodes.
# $refs: issue numbers that a commit of the release closes with a keyword (Closes #N).
# An item is finished when it is not Done yet and one of these holds:
#   - Status is Release or Review (implementation is done, the release ships it);
#   - its issue is already closed;
#   - a commit of the release closes its issue, whatever the Status.
# `held` is true when the issue body still has an unticked `- [ ] Task`: such an item is not
# done yet, so it is listed but neither moved nor closed (an explicit Closes keyword overrides).
[ .[]
  | select(.content.repository.nameWithOwner == $repo)
  | (.fieldValueByName.name // "") as $s
  | select($s != "Done")
  | select($s == "Release" or $s == "Review" or .content.state == "CLOSED" or ((.content.number // -1) as $n | $refs | index($n)))
  | ((.content.number // -1) as $n | ($refs | index($n)) != null) as $named
  | (((.content.body // "") | test("(^|\n)- \\[ \\] Task")) and ($named | not) and .content.state != "CLOSED") as $held
  | { id: .id, number: .content.number, state: .content.state, from: ($s | if . == "" then "none" else . end), held: $held }
]
