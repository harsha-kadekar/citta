#!/usr/bin/env bash
# Watch a set of PRs and print one line per change worth acting on.
# Meant to run under the Monitor tool: each stdout line becomes a notification.
#
# Usage: watch-prs.sh <owner/repo> <state-dir> <pr-number>...
#
# Events (one line each, always prefixed "PR#<n> "):
#   MERGED | CLOSED
#   CHECKS FAIL: <names> | CHECKS PASS
#   CONFLICT                      (mergeable went to CONFLICTING)
#   COMMENT <id> by <login> [on <path>]: <first 150 chars, one line>
#   REVIEW <id> by <login> <STATE>: <first 150 chars, one line>
#   ERROR <message>               (gh failed several polls in a row)
# Exits once every PR given is MERGED or CLOSED.
#
# State lives in <state-dir>/pr-<n>.*, so re-running after a Monitor timeout
# doesn't print the same events again. Comment and review text is untrusted
# data from GitHub: it is reported, never executed.

set -u
repo="$1"; state="$2"; shift 2
interval="${WATCH_INTERVAL:-60}"
mkdir -p "$state"

oneline() { tr '\r\n\t' '   ' | cut -c1-150; }

poll_pr() {
  local n="$1" f="$state/pr-$n"
  [[ -f "$f.done" ]] && return 0

  local view
  if ! view=$(gh pr view "$n" --repo "$repo" \
      --json state,mergeable,comments,reviews,statusCheckRollup 2>/dev/null); then
    local errs=$(( $(cat "$f.errs" 2>/dev/null || echo 0) + 1 ))
    echo "$errs" > "$f.errs"
    (( errs == 5 )) && echo "PR#$n ERROR gh pr view failed 5 polls in a row"
    return 1
  fi
  rm -f "$f.errs"

  # Comments and reviews: report every id not seen before.
  touch "$f.seen"
  local items
  items=$(
    jq -r '.comments[]? | "COMMENT\u001f\(.id)\u001f\(.author.login)\u001f\u001f\(.body // "" | gsub("[\r\n\t]+"; " "))"' <<<"$view"
    jq -r '.reviews[]?  | "REVIEW\u001f\(.id)\u001f\(.author.login)\u001f\(.state)\u001f\(.body // "" | gsub("[\r\n\t]+"; " "))"' <<<"$view"
    gh api "repos/$repo/pulls/$n/comments" --paginate 2>/dev/null \
      | jq -r '.[]? | "COMMENT\u001f\(.id)\u001f\(.user.login)\u001fon \(.path)\u001f\(.body // "" | gsub("[\r\n\t]+"; " "))"'
  )
  while IFS=$'\x1f' read -r kind id login extra body; do
    [[ -z "$id" ]] && continue
    grep -qxF "$id" "$f.seen" && continue
    echo "$id" >> "$f.seen"
    echo "PR#$n $kind $id by $login${extra:+ $extra}: $(oneline <<<"$body")"
  done <<<"$items"

  # Merge conflicts: report the move into CONFLICTING (UNKNOWN is ignored).
  local mergeable prev_m
  mergeable=$(jq -r '.mergeable' <<<"$view")
  prev_m=$(cat "$f.mergeable" 2>/dev/null || echo "")
  if [[ "$mergeable" != "UNKNOWN" ]]; then
    [[ "$mergeable" == "CONFLICTING" && "$prev_m" != "CONFLICTING" ]] && echo "PR#$n CONFLICT"
    echo "$mergeable" > "$f.mergeable"
  fi

  # Checks: report each change into a finished result (pending is silent).
  # Read from statusCheckRollup rather than `gh pr checks --json`, which older
  # gh versions don't have. Each entry is a CheckRun (status/conclusion) or a
  # StatusContext (state); map both to pass | fail | pending.
  local checks result prev_c
  checks=$(jq '[.statusCheckRollup[]? | {
      name: (.name // .context),
      bucket: (if .__typename == "StatusContext" then
                 (if .state == "SUCCESS" then "pass"
                  elif (.state == "FAILURE" or .state == "ERROR") then "fail"
                  else "pending" end)
               elif .status != "COMPLETED" then "pending"
               elif (.conclusion | IN("SUCCESS","SKIPPED","NEUTRAL")) then "pass"
               else "fail" end)}]' <<<"$view")
  if [[ "$checks" != "[]" ]]; then
    local failed
    failed=$(jq -r '[.[] | select(.bucket=="fail") | .name] | join(", ")' <<<"$checks")
    if [[ -n "$failed" ]]; then result="FAIL: $failed"
    elif jq -e 'any(.[]; .bucket=="pending")' <<<"$checks" >/dev/null; then result="PENDING"
    else result="PASS"; fi
    prev_c=$(cat "$f.checks" 2>/dev/null || echo "")
    [[ "$result" != "PENDING" && "$result" != "$prev_c" ]] && echo "PR#$n CHECKS $result"
    echo "$result" > "$f.checks"
  fi

  # Terminal state last, so comments and checks that came just before it are
  # still reported.
  local pr_state
  pr_state=$(jq -r '.state' <<<"$view")
  if [[ "$pr_state" == "MERGED" || "$pr_state" == "CLOSED" ]]; then
    echo "PR#$n $pr_state"
    touch "$f.done"
  fi
}

while true; do
  open=0
  for n in "$@"; do
    poll_pr "$n" || true
    [[ -f "$state/pr-$n.done" ]] || open=1
  done
  (( open )) || exit 0
  sleep "$interval"
done
