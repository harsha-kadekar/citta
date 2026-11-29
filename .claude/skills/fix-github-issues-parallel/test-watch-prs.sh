#!/usr/bin/env bash
# Tests for watch-prs.sh. Needs only bash, jq and coreutils.
#
# Usage: test-watch-prs.sh            (tests the watch-prs.sh next to this file)
#        WATCH_SCRIPT=<path> test-watch-prs.sh
#
# A fake `gh` goes first on PATH. For `gh pr view <n>` it serves
# $MOCK_DIR/view-<n>-<k>, where k counts that PR's calls (the last file repeats
# once the sequence runs out). A file holding just `!FAIL` makes gh exit 1.
# For `gh api .../pulls/<n>/comments` it serves $MOCK_DIR/api-<n> (default []).
# Each scenario runs the watcher with WATCH_INTERVAL=0 under `timeout` and
# compares its exact stdout.

set -u
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
script="${WATCH_SCRIPT:-$here/watch-prs.sh}"
root="$(mktemp -d "${TMPDIR:-/tmp}/test-watch-prs.XXXXXX")"
trap 'rm -rf "$root"' EXIT

mkdir -p "$root/bin"
cat > "$root/bin/gh" <<'EOF'
#!/usr/bin/env bash
mock="$MOCK_DIR"
if [[ "$1" == pr && "$2" == view ]]; then
  n="$3"
  c=$(( $(cat "$mock/count-$n" 2>/dev/null || echo 0) + 1 ))
  echo "$c" > "$mock/count-$n"
  f="$mock/view-$n-$c"
  if [[ ! -f "$f" ]]; then
    k=1
    while [[ -f "$mock/view-$n-$((k + 1))" ]]; do k=$((k + 1)); done
    f="$mock/view-$n-$k"
  fi
  [[ "$(cat "$f")" == "!FAIL" ]] && exit 1
  cat "$f"
elif [[ "$1" == api ]]; then
  n=$(sed -E 's#.*/pulls/([0-9]+)/comments.*#\1#' <<<"$2")
  cat "$mock/api-$n" 2>/dev/null || echo '[]'
else
  echo "fake gh: unexpected args: $*" >&2
  exit 2
fi
EOF
chmod +x "$root/bin/gh"

pass=0; fail=0
scenario=""; mock=""; state=""

begin() {
  scenario="$1"
  mock="$root/$scenario/mock"; state="$root/$scenario/state"
  mkdir -p "$mock" "$state"
}

# view <pr> <k> <json-or-raw-text>
view() { printf '%s\n' "$3" > "$mock/view-$1-$2"; }

# pr <state> <sha> <checks-json> [comments-json] [reviews-json]
pr() {
  jq -cn --arg s "$1" --arg sha "$2" --argjson checks "$3" \
    --argjson comments "${4:-[]}" --argjson reviews "${5:-[]}" \
    '{state: $s, headRefOid: $sha, mergeable: "MERGEABLE",
      comments: $comments, reviews: $reviews, statusCheckRollup: $checks}'
}

# run_check <conclusion>: one finished CheckRun named "test"
run_check() {
  printf '{"__typename":"CheckRun","name":"test","status":"COMPLETED","conclusion":"%s"}' "$1"
}
SHA_A=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
SHA_B=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
FAIL_TEST="[$(run_check FAILURE)]"
PASS_TEST="[$(run_check SUCCESS)]"

# expect <exit-code> <expected stdout> -- <watcher args...>
# T=<seconds> overrides the timeout (exit 124 means the watcher was still running).
expect() {
  local want_rc="$1" want="$2"; shift 3
  local got rc
  got=$(MOCK_DIR="$mock" PATH="$root/bin:$PATH" WATCH_INTERVAL=0 \
        timeout "${T:-10}" "$script" owner/repo "$state" "$@" 2>"$root/$scenario/stderr")
  rc=$?
  if [[ "$got" == "$want" && "$rc" == "$want_rc" ]]; then
    pass=$((pass + 1)); echo "ok   $scenario"
  else
    fail=$((fail + 1)); echo "FAIL $scenario"
    echo "  exit: want $want_rc, got $rc"
    diff <(printf '%s\n' "$want") <(printf '%s\n' "$got") | sed 's/^/  /'
  fi
}

# expect_file <path> <content>
expect_file() {
  local got; got=$(cat "$1" 2>/dev/null || echo "<missing>")
  if [[ "$got" == "$2" ]]; then
    pass=$((pass + 1)); echo "ok   $scenario: $(basename "$1") is '$2'"
  else
    fail=$((fail + 1)); echo "FAIL $scenario: $(basename "$1") want '$2', got '$got'"
  fi
}

# ---------------------------------------------------------------------------
# A fix is pushed and the new head fails the same check, with no poll seeing
# PENDING in between: each head gets its own CHECKS FAIL.
begin repeated-fail-new-head
view 1 1 "$(pr OPEN "$SHA_A" "$FAIL_TEST")"
view 1 2 "$(pr OPEN "$SHA_B" "$FAIL_TEST")"
view 1 3 "$(pr MERGED "$SHA_B" "$FAIL_TEST")"
expect 0 "PR#1 CHECKS FAIL: test
PR#1 CHECKS FAIL: test
PR#1 MERGED" -- 1

# The same head polled twice reports its result once.
begin pass-same-head-once
view 1 1 "$(pr OPEN "$SHA_A" "$PASS_TEST")"
view 1 2 "$(pr OPEN "$SHA_A" "$PASS_TEST")"
view 1 3 "$(pr MERGED "$SHA_A" "$PASS_TEST")"
expect 0 "PR#1 CHECKS PASS
PR#1 MERGED" -- 1

# Pending is silent, a head with no checks is silent, and a new head that
# passes after pending reports once.
begin pending-and-no-checks
view 1 1 "$(pr OPEN "$SHA_A" '[]')"
view 1 2 "$(pr OPEN "$SHA_A" '[{"__typename":"CheckRun","name":"test","status":"IN_PROGRESS","conclusion":null}]')"
view 1 3 "$(pr OPEN "$SHA_A" "$PASS_TEST")"
view 1 4 "$(pr OPEN "$SHA_B" '[]')"
view 1 5 "$(pr MERGED "$SHA_B" '[{"__typename":"StatusContext","context":"ci/legacy","state":"SUCCESS"}]')"
expect 0 "PR#1 CHECKS PASS
PR#1 CHECKS PASS
PR#1 MERGED" -- 1

# gh output that is empty, not JSON, or the wrong shape is an error for that
# poll: nothing is reported (never a PASS), and the 5th bad poll in a row
# prints one ERROR. The watcher then recovers.
begin malformed-json
view 1 1 ''
view 1 2 'not json {'
view 1 3 '!FAIL'
view 1 4 '{"state":"OPEN"}'
view 1 5 "$(pr OPEN "$SHA_A" '"oops"')"
view 1 6 "$(pr OPEN "$SHA_A" '[]')"
view 1 7 "$(pr OPEN "$SHA_A" "$PASS_TEST")"
view 1 8 "$(pr MERGED "$SHA_A" "$PASS_TEST")"
expect 0 "PR#1 ERROR gh pr view failed or returned bad data 5 polls in a row
PR#1 CHECKS PASS
PR#1 MERGED" -- 1

# Fewer than 5 bad polls in a row: no ERROR, no PASS from the bad polls.
begin malformed-below-threshold
view 1 1 ''
view 1 2 'garbage'
view 1 3 "$(pr OPEN "$SHA_A" "$FAIL_TEST")"
view 1 4 "$(pr MERGED "$SHA_A" "$FAIL_TEST")"
expect 0 "PR#1 CHECKS FAIL: test
PR#1 MERGED" -- 1

# A bad response from the inline-comments API is also an error for that poll.
begin bad-inline-comments
printf '%s\n' '{"message":"Bad credentials"}' > "$mock/api-1"
view 1 1 "$(pr OPEN "$SHA_A" "$PASS_TEST")"
T=3 expect 124 "PR#1 ERROR gh pr view failed or returned bad data 5 polls in a row" -- 1

# A closed PR is still polled while other PRs are open; when it reopens it is
# reported and watched normally again.
begin closed-then-reopened
view 1 1 "$(pr CLOSED "$SHA_A" '[]')"
view 1 2 "$(pr CLOSED "$SHA_A" '[]')"
view 1 3 "$(pr OPEN "$SHA_A" '[]')"
view 1 4 "$(pr OPEN "$SHA_B" "$PASS_TEST")"
view 1 5 "$(pr MERGED "$SHA_B" "$PASS_TEST")"
view 2 1 "$(pr OPEN "$SHA_A" '[]')"
view 2 6 "$(pr MERGED "$SHA_A" '[]')"
for k in 2 3 4 5; do view 2 "$k" "$(pr OPEN "$SHA_A" '[]')"; done
expect 0 "PR#1 CLOSED
PR#1 REOPENED
PR#1 CHECKS PASS
PR#1 MERGED
PR#2 MERGED" -- 1 2
expect_file "$state/pr-1.done" MERGED

# Every PR closed: the watcher exits. Restarting it re-checks the closed PR
# once and, if still closed, prints nothing and exits.
begin all-closed-exits
view 1 1 "$(pr CLOSED "$SHA_A" '[]')"
expect 0 "PR#1 CLOSED" -- 1
expect_file "$state/pr-1.done" CLOSED
expect 0 "" -- 1

# Merged is final: a merged PR is never polled again.
begin merged-is-final
view 1 1 "$(pr MERGED "$SHA_A" '[]')"
expect 0 "PR#1 MERGED" -- 1
expect_file "$state/pr-1.done" MERGED
expect 0 "" -- 1
expect_file "$mock/count-1" 1

# State written by the previous version of the script: empty .done markers,
# .checks without a head SHA. Nothing already reported is reported again.
begin legacy-state
: > "$state/pr-1.done"                  # was MERGED
: > "$state/pr-3.done"                  # was CLOSED
echo c1 > "$state/pr-2.seen"
echo PASS > "$state/pr-2.checks"
echo MERGEABLE > "$state/pr-2.mergeable"
echo "FAIL: test" > "$state/pr-4.checks"
echo PENDING > "$state/pr-5.checks"
view 1 1 "$(pr MERGED "$SHA_A" "$PASS_TEST")"
view 3 1 "$(pr CLOSED "$SHA_A" '[]')"
view 2 1 "$(pr OPEN "$SHA_A" "$PASS_TEST" '[{"id":"c1","author":{"login":"alice"},"body":"old"}]')"
view 2 2 "$(pr MERGED "$SHA_A" "$PASS_TEST" '[{"id":"c1","author":{"login":"alice"},"body":"old"}]')"
view 4 1 "$(pr OPEN "$SHA_A" "$PASS_TEST")"
view 4 2 "$(pr MERGED "$SHA_A" "$PASS_TEST")"
view 5 1 "$(pr OPEN "$SHA_A" "$FAIL_TEST")"
view 5 2 "$(pr MERGED "$SHA_A" "$FAIL_TEST")"
expect 0 "PR#4 CHECKS PASS
PR#5 CHECKS FAIL: test
PR#2 MERGED
PR#4 MERGED
PR#5 MERGED" -- 1 2 3 4 5
expect_file "$state/pr-1.done" MERGED
expect_file "$state/pr-3.done" CLOSED

# An older empty .done marker on a PR that is open again: it was CLOSED and
# has been reopened since.
begin legacy-done-reopened
: > "$state/pr-1.done"
view 1 1 "$(pr OPEN "$SHA_A" '[]')"
view 1 2 "$(pr MERGED "$SHA_A" '[]')"
expect 0 "PR#1 REOPENED
PR#1 MERGED" -- 1

# Multiline comment and review bodies come out as one line each.
begin multiline-comment
view 1 1 "$(pr OPEN "$SHA_A" '[]' \
  '[{"id":"IC_1","author":{"login":"alice"},"body":"first line\r\nsecond\n\nthird"}]' \
  '[{"id":"PRR_1","author":{"login":"bob"},"state":"APPROVED","body":"looks\ngood"}]')"
view 1 2 "$(pr MERGED "$SHA_A" '[]')"
printf '%s\n' '[{"id":7,"user":{"login":"carol"},"path":"lib/a.dart","body":"x\ny\tz"}]' > "$mock/api-1"
expect 0 "PR#1 COMMENT IC_1 by alice: first line second third
PR#1 REVIEW PRR_1 by bob APPROVED: looks good
PR#1 COMMENT 7 by carol on lib/a.dart: x y z
PR#1 MERGED" -- 1

echo
echo "$pass passed, $fail failed"
(( fail == 0 ))
