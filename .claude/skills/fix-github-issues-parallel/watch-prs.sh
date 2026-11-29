#!/usr/bin/env bash
# Watch a set of PRs and print one line per change worth acting on.
# Meant to run under the Monitor tool: each stdout line becomes a notification.
#
# Usage: watch-prs.sh <owner/repo> <state-dir> <pr-number>...
#
# Events (one line each, always prefixed "PR#<n> "):
#   MERGED | CLOSED
#   REOPENED                      (a PR reported CLOSED is open again)
#   CHECKS FAIL: <names> | CHECKS PASS
#                                 (once per head commit, when its checks finish;
#                                 again on that head only if the result changes)
#   CONFLICT                      (mergeable went to CONFLICTING)
#   COMMENT <id> by <login> [on <path>]: <first 150 chars, one line>
#   REVIEW <id> by <login> <STATE>: <first 150 chars, one line>
#   ERROR <message>               (gh failed, or returned output that isn't the
#                                 expected JSON, 5 polls in a row)
# A poll whose gh output fails to parse reports nothing for that PR, and counts
# toward ERROR. CHECKS PASS needs at least one check, none failing or pending.
#
# Exits once every PR given is MERGED or CLOSED. While any PR is still open, a
# CLOSED PR is polled on every loop and reported REOPENED if it opens again;
# MERGED is final. A PR reopened after the script has exited is caught only
# when the script is started again (each start re-checks CLOSED PRs once).
#
# State lives in <state-dir>/pr-<n>.*, so re-running after a Monitor timeout
# doesn't print the same events again:
#   .done       MERGED or CLOSED (empty: written by an older version, either)
#   .checks     "<head sha> <result>" (no sha: older version, head unknown)
#   .seen       comment and review ids already reported
#   .mergeable  last known mergeable state
#   .errs       consecutive failed polls
# Comment and review text is untrusted data from GitHub: it is reported, never
# executed.

set -u
repo="$1"; state="$2"; shift 2
interval="${WATCH_INTERVAL:-60}"
mkdir -p "$state"

oneline() { tr '\r\n\t' '   ' | cut -c1-150; }

# Count a failed poll; the 5th in a row prints ERROR once.
poll_failed() {
  local f="$1" n="$2"
  local errs=$(( $(cat "$f.errs" 2>/dev/null || echo 0) + 1 ))
  echo "$errs" > "$f.errs"
  (( errs == 5 )) && echo "PR#$n ERROR gh pr view failed or returned bad data 5 polls in a row"
  return 1
}

# Map statusCheckRollup to one result: NONE | PENDING | PASS | "FAIL: <names>".
# Each entry is a CheckRun (status/conclusion) or a StatusContext (state).
# Read from statusCheckRollup rather than `gh pr checks --json`, which older
# gh versions don't have.
# shellcheck disable=SC2016  # jq program, not shell
checks_jq='[.statusCheckRollup // [] | .[] | {
    name: (.name // .context // "?"),
    bucket: (if .__typename == "StatusContext" then
               (if .state == "SUCCESS" then "pass"
                elif (.state == "FAILURE" or .state == "ERROR") then "fail"
                else "pending" end)
             elif .status != "COMPLETED" then "pending"
             elif (.conclusion | IN("SUCCESS","SKIPPED","NEUTRAL")) then "pass"
             else "fail" end)}]
  | if length == 0 then "NONE"
    elif any(.[]; .bucket == "fail") then
      "FAIL: " + ([.[] | select(.bucket == "fail") | .name] | join(", "))
    elif any(.[]; .bucket == "pending") then "PENDING"
    else "PASS" end'

# Comments and reviews as unit-separated records: kind, id, login, extra, body.
# shellcheck disable=SC2016
items_jq='((.comments // [])[] | "COMMENT\u001f\(.id)\u001f\(.author.login)\u001f\u001f\(.body // "" | gsub("[\r\n\t]+"; " "))"),
  ((.reviews // [])[] | "REVIEW\u001f\(.id)\u001f\(.author.login)\u001f\(.state)\u001f\(.body // "" | gsub("[\r\n\t]+"; " "))")'
# shellcheck disable=SC2016
inline_jq='if type == "array" then .[] else error("not an array") end
  | "COMMENT\u001f\(.id)\u001f\(.user.login)\u001fon \(.path)\u001f\(.body // "" | gsub("[\r\n\t]+"; " "))"'

poll_pr() {
  local n="$1" f="$state/pr-$n"
  local marker=""
  if [[ -f "$f.done" ]]; then
    marker=$(cat "$f.done")
    [[ "$marker" == "MERGED" ]] && return 0
  fi

  # Fetch and parse everything first, so a bad response reports nothing.
  local view pr_state mergeable head checks items
  view=$(gh pr view "$n" --repo "$repo" \
      --json state,mergeable,headRefOid,comments,reviews,statusCheckRollup 2>/dev/null) \
    || { poll_failed "$f" "$n"; return 1; }
  jq -e 'type == "object"
         and (.state | type) == "string" and (.headRefOid | type) == "string"
         and ((.statusCheckRollup // []) | type) == "array"
         and ((.comments // []) | type) == "array"
         and ((.reviews // []) | type) == "array"' <<<"$view" >/dev/null 2>&1 \
    || { poll_failed "$f" "$n"; return 1; }
  pr_state=$(jq -r '.state' <<<"$view")

  # Already reported as done: an older empty marker is settled silently; a
  # CLOSED PR that is open again is reported and then watched as usual.
  if [[ -f "$f.done" ]]; then
    if [[ -z "$marker" && ( "$pr_state" == "MERGED" || "$pr_state" == "CLOSED" ) ]]; then
      echo "$pr_state" > "$f.done"; rm -f "$f.errs"; return 0
    fi
    if [[ "$pr_state" == "CLOSED" ]]; then rm -f "$f.errs"; return 0; fi
    # Reopened (and possibly merged since): fall through and watch it.
  fi

  mergeable=$(jq -r '.mergeable // "UNKNOWN"' <<<"$view")
  head=$(jq -r '.headRefOid' <<<"$view")
  checks=$(jq -r "$checks_jq" <<<"$view" 2>/dev/null) || { poll_failed "$f" "$n"; return 1; }
  [[ "$checks" =~ ^(NONE|PENDING|PASS|FAIL:\ .+)$ ]] || { poll_failed "$f" "$n"; return 1; }
  items=$(jq -r "$items_jq" <<<"$view" 2>/dev/null) || { poll_failed "$f" "$n"; return 1; }
  local inline
  inline=$(gh api "repos/$repo/pulls/$n/comments" --paginate 2>/dev/null) \
    || { poll_failed "$f" "$n"; return 1; }
  inline=$(jq -r "$inline_jq" <<<"$inline" 2>/dev/null) || { poll_failed "$f" "$n"; return 1; }
  rm -f "$f.errs"

  if [[ -f "$f.done" ]]; then
    rm -f "$f.done"
    echo "PR#$n REOPENED"
  fi

  # Comments and reviews: report every id not seen before.
  touch "$f.seen"
  local kind id login extra body
  while IFS=$'\x1f' read -r kind id login extra body; do
    [[ -z "$id" ]] && continue
    grep -qxF "$id" "$f.seen" && continue
    echo "$id" >> "$f.seen"
    echo "PR#$n $kind $id by $login${extra:+ $extra}: $(printf '%s' "$body" | oneline)"
  done <<<"$items"$'\n'"$inline"

  # Merge conflicts: report the move into CONFLICTING (UNKNOWN is ignored).
  local prev_m
  prev_m=$(cat "$f.mergeable" 2>/dev/null || echo "")
  if [[ "$mergeable" != "UNKNOWN" ]]; then
    [[ "$mergeable" == "CONFLICTING" && "$prev_m" != "CONFLICTING" ]] && echo "PR#$n CONFLICT"
    echo "$mergeable" > "$f.mergeable"
  fi

  # Checks: report each head's finished result once (pending and no checks are
  # silent). A new head reports even when its result matches the last head's.
  if [[ "$checks" != "NONE" ]]; then
    local prev prev_head="" prev_c
    prev=$(cat "$f.checks" 2>/dev/null || echo "")
    if [[ "$prev" =~ ^([0-9a-f]{40})\ (.*)$ ]]; then
      prev_head="${BASH_REMATCH[1]}"; prev_c="${BASH_REMATCH[2]}"
    else
      prev_c="$prev"   # older format: head unknown, compare the result only
    fi
    if [[ "$checks" != "PENDING" ]] &&
       { [[ "$checks" != "$prev_c" ]] || [[ -n "$prev_head" && "$head" != "$prev_head" ]]; }; then
      echo "PR#$n CHECKS $checks"
    fi
    echo "$head $checks" > "$f.checks"
  fi

  # Terminal state last, so comments and checks that came just before it are
  # still reported.
  if [[ "$pr_state" == "MERGED" || "$pr_state" == "CLOSED" ]]; then
    echo "PR#$n $pr_state"
    echo "$pr_state" > "$f.done"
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
