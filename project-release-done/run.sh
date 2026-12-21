#!/usr/bin/env bash
# Move the board items finished by a release to Done.
# Env: OWNER, NUMBER, REPO (owner/name), TAG (the new release tag),
#      GH_TOKEN (project scope), ISSUES_TOKEN (closes issues; defaults to GH_TOKEN), DRY_RUN=1 to only print.
set -eo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GH="${GH:-gh}"

if [ -z "$GH_TOKEN" ]; then
  echo "::error title=PROJECT_TOKEN is missing::Set the PROJECT_TOKEN organization secret (a token with the project scope) and give this repository access to it. No board item was moved and no issue was closed." >&2
  exit 1
fi

QUERY='query($owner: String!, $number: Int!, $endCursor: String) {
  organization(login: $owner) { projectV2(number: $number) {
    id
    field(name: "Status") { ... on ProjectV2SingleSelectField { id options { id name } } }
    items(first: 100, after: $endCursor) {
      pageInfo { hasNextPage endCursor }
      nodes {
        id
        fieldValueByName(name: "Status") { ... on ProjectV2ItemFieldSingleSelectValue { name } }
        content { ... on Issue { number state body repository { nameWithOwner } } }
      }
    }
  } }
}'

pages="$("$GH" api graphql --paginate -f query="$QUERY" -F owner="$OWNER" -F number="$NUMBER")"

project_id="$(printf '%s' "$pages" | jq -rs '.[0].data.organization.projectV2.id')"
field_id="$(printf '%s' "$pages" | jq -rs '.[0].data.organization.projectV2.field.id')"
done_id="$(printf '%s' "$pages" | jq -rs '.[0].data.organization.projectV2.field.options[] | select(.name == "Done") | .id')"
[ -n "$project_id" ] && [ -n "$field_id" ] && [ -n "$done_id" ] || { echo "board ids not found" >&2; exit 1; }

# Issues that a commit of this release closes with a keyword (Closes/Fixes/Resolves #N).
refs='[]'
if [ -n "$TAG" ]; then
  prev="$("$GH" release list -R "$REPO" --limit 20 --json tagName --jq "[.[].tagName] | .[(index(\"$TAG\") // -2) + 1] // empty" 2>/dev/null || true)"
  if [ -n "$prev" ]; then
    refs="$("$GH" api "repos/$REPO/compare/$prev...$TAG" --jq '[.commits[].commit.message] | join("\n")' 2>/dev/null \
      | grep -ioE '(close[sd]?|fix(e[sd])?|resolve[sd]?) +#[0-9]+' | grep -oE '[0-9]+$' | sort -un | jq -Rs '[split("\n")[] | select(. != "") | tonumber]' || true)"
    [ -n "$refs" ] || refs='[]'
  fi
fi

moves="$(printf '%s' "$pages" \
  | jq -s '[.[].data.organization.projectV2.items.nodes[]]' \
  | jq -c --arg repo "$REPO" --argjson refs "$refs" -f "$HERE/select.jq")"

held="$(printf '%s' "$moves" | jq -c '[.[] | select(.held)]')"
moves="$(printf '%s' "$moves" | jq -c '[.[] | select(.held | not)]')"
printf '%s' "$held" | jq -r '.[] | "::warning title=Issue #\(.number) not released::Task checkboxes are still open, so the issue stays in \(.from) and open."'

count="$(printf '%s' "$moves" | jq 'length')"
echo "release: $count item(s) of $REPO go to Done"
printf '%s' "$moves" | jq -r '.[] | "  #\(.number) (\(.from), \(.state))"'

[ "$DRY_RUN" = "1" ] && exit 0
printf '%s' "$moves" | jq -c '.[]' | while read -r row; do
  item="$(printf '%s' "$row" | jq -r '.id')"
  number="$(printf '%s' "$row" | jq -r '.number')"
  state="$(printf '%s' "$row" | jq -r '.state')"
  "$GH" project item-edit --project-id "$project_id" --id "$item" \
    --field-id "$field_id" --single-select-option-id "$done_id" >/dev/null
  # The release closes the issue. A close failure must not stop the other items.
  if [ "$state" = "OPEN" ]; then
    GH_TOKEN="${ISSUES_TOKEN:-$GH_TOKEN}" "$GH" issue close "$number" -R "$REPO" --reason completed \
      --comment "Released${TAG:+ in $TAG}." >/dev/null || echo "could not close #$number" >&2
  fi
done
