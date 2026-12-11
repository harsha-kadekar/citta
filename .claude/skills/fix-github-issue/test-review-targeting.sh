#!/usr/bin/env bash
# Checks that the review steps point /code-review and codex at the issue's own
# worktree, and say how to check that findings belong to the issue (issue #154).
# Needs only bash, grep and awk. This is a manual check, not wired into CI (by
# decision on #154): run it after editing either skill's review steps.
#
# Usage: test-review-targeting.sh
#        FIX_SKILL=<path> PARALLEL_SKILL=<path> test-review-targeting.sh

set -u
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fix="${FIX_SKILL:-$here/SKILL.md}"
par="${PARALLEL_SKILL:-$here/../fix-github-issues-parallel/SKILL.md}"

fails=0
pass=0

# Every inline amend, push or changed-file-list command in the parallel prompt
# must carry the worktree prefix: one that starts right after a backtick has
# none. (Bare `git diff origin/master...HEAD` is allowed: it describes the
# reviewer's diff, it isn't a command to run.)
bare_cmds() {
  grep -oE '`git (commit --amend|push --force-with-lease|push -u|diff --name-only|ls-files)' <<<"$(norm "$1")"
}

# Prints the lines of file $1 from the first line matching regex $2 up to (not
# including) the next line matching regex $3.
# Patterns go through ENVIRON, not -v, so awk doesn't process their backslashes.
section() {
  START="$2" STOP="$3" awk '
    found && $0 ~ ENVIRON["STOP"] { exit }
    $0 ~ ENVIRON["START"] { found = 1 }
    found { print }
  ' "$1"
}

# need_section <name> <text>: a section that went missing (a renamed heading)
# fails here rather than letting `reject` pass on empty text.
need_section() {
  if [[ -z "$2" ]]; then
    echo "FAIL: section not found: $1"
    exit 1
  fi
}

# Joins a section's lines into one, dropping blockquote markers and repeated
# spaces, so a phrase still matches when the Markdown reflows it across lines.
norm() {
  sed -e 's/^> \{0,1\}//' <<<"$1" | tr '\n' ' ' | sed -e 's/  */ /g'
}

# expect <description> <text> <fixed-string>...: every string must occur
# (case-insensitive, so wording can start a sentence or not).
expect() {
  local desc="$1" text
  text="$(norm "$2")"
  shift 2
  local s
  for s in "$@"; do
    if ! grep -qiF -- "$s" <<<"$text"; then
      echo "FAIL: $desc (missing: $s)"
      fails=$((fails + 1))
      return
    fi
  done
  echo "ok: $desc"
  pass=$((pass + 1))
}

# reject <description> <text> <fixed-string>: the string must not occur.
reject() {
  if grep -qiF -- "$3" <<<"$(norm "$2")"; then
    echo "FAIL: $1 (still says: $3)"
    fails=$((fails + 1))
  else
    echo "ok: $1"
    pass=$((pass + 1))
  fi
}

for f in "$fix" "$par"; do
  if [[ ! -f "$f" ]]; then
    echo "FAIL: skill file not found: $f"
    exit 1
  fi
done

step7="$(section "$fix" '^## 7\.' '^## 8\.')"
s7a="$(section "$fix" '^\*\*7a\.' '^\*\*7b\.')"
s7b="$(section "$fix" '^\*\*7b\.' '^Fix/verify process')"
need_section "step 7" "$step7"
need_section "7a" "$s7a"
need_section "7b" "$s7b"

expect "step 7 confirms the shell is in the issue's worktree before reviewing" "$step7" \
  'cd <worktree> && realpath . && git rev-parse --show-toplevel' "don't run the review"
reject "step 7 needs no command substitution (a permission prompt)" "$step7" '$('
bare="$(grep -E '^ *(git|codex) ' <<<"$step7")"
if [[ -n "$bare" ]]; then
  echo "FAIL: step 7 command lines without the cd <worktree> && prefix:"
  echo "$bare"
  fails=$((fails + 1))
else
  echo "ok: every step 7 command line starts with cd <worktree> &&"
  pass=$((pass + 1))
fi
expect "a clean result rests on the worktree check, not on a file list" "$step7" \
  'the worktree check is what proves a clean result' 're-run once asking for them'
expect "step 7 fetches before building the changed-file list" "$step7" \
  'cd <worktree> && git fetch origin'
expect "codex's non-empty-diff pre-check runs inside the worktree" "$step7" \
  'cd <worktree> && git diff --stat HEAD' 'cd <worktree> && git diff --stat origin/master...HEAD'
expect "step 7 says <worktree> is canonical (symlinks resolved)" "$step7" \
  'canonical absolute path'
expect "7a passes an explicit worktree path target to /code-review" "$s7a" \
  'explicit target' 'worktree path'
reject "7a no longer reviews the implicit current diff" "$s7a" \
  'against the current diff'
expect "step 7 lists the issue's own changed files" "$step7" \
  'git diff --name-only origin/master...HEAD' 'git diff --name-only HEAD' \
  'git ls-files --others --exclude-standard'
expect "7a points back to the full findings check, mixed-result rule included" "$s7a" \
  'keep in-scope findings, discard only when none relate to this diff'
reject "7a no longer has the overbroad short form" "$s7a" \
  'discard and re-run on a mismatch'
expect "step 7 needs proof of targeting before a clean result counts" "$step7" \
  'files it reviewed'
expect "7a says a ref target misses uncommitted fixes" "$s7a" \
  'a ref target sees only committed work'
reject "7a doesn't recommend a branch target" "$s7a" 'pass the branch'
expect "7a names the merge-base diff, not a two-dot diff" "$s7a" \
  'git diff origin/master...HEAD' 'two-dot'
expect "step 7 runs every review command inside the worktree" "$step7" \
  'cd <worktree> &&'
expect "step 7 treats an empty changed-file list as a mis-targeted review" "$step7" \
  'list is empty'
expect "step 7 leaves stray files out of the changed-file list" "$step7" \
  'stray'
expect "step 7 gives codex its own clean-result check" "$step7" \
  'git diff --stat'
expect "7b's amend is pushed under step 8's rule" "$s7b" \
  'step 8'
expect "step 7 keeps in-scope findings from a mixed result" "$step7" \
  'keep the in-scope findings'
expect "7b stages by name and amends without an editor before --base" "$s7b" \
  'git add <paths>' 'git commit --amend --no-edit' 'git status --short -- <paths>'
expect "step 7 still counts findings on unchanged callers the diff breaks" "$step7" \
  'caller of a changed function'
expect "step 7 re-runs a wrong-tree review once, then stops and reports" "$step7" \
  're-run once' 'stop and report'
expect "step 7 says what the worktree path target means" "$step7" \
  'review the diff from the merge base'
expect "7b amends before a --base review so the newest fix is in it" "$s7b" \
  'amend first'
expect "7b runs codex from the worktree root" "$s7b" \
  'worktree root' 'sandbox_mode=read-only --uncommitted' 'sandbox_mode=read-only --base origin/master'
expect "7b applies the same findings check to codex" "$s7b" \
  'keep in-scope findings, discard only when none relate to this diff'
reject "7b leaves rebasing to the conflict flow (no stash-and-rebase detour)" "$s7b" \
  'stash'
expect "7b force-pushes the amend before reporting clean when a PR exists" "$s7b" \
  'before reporting the round clean'
expect "7b amends again after codex fixes and the log entry" "$s7b" \
  'amend again'
expect "7b states that codex --base diffs from the merge base" "$s7b" \
  'diffs from the merge base'
expect "7b moves stray untracked files aside, never deleting them unasked" "$s7b" \
  'stray untracked files' "never delete them without the user's OK"
expect "7b runs its git steps inside the worktree" "$s7b" \
  'cd <worktree> && git add <paths>' 'cd <worktree> && git commit --amend --no-edit'

s89="$(section "$fix" '^## 8\.' '^ZZZ_END')"
need_section "steps 8-9" "$s89"
expect "steps 8-9 run git commands inside the worktree too" "$s89" \
  'cd <worktree> &&' 'git add <paths>'
bare89="$(grep -oE '`git (commit|push|merge-base|reset|diff|add <paths>)[^`]*`' <<<"$(norm "$s89")")"
if [[ -n "$bare89" ]]; then
  echo "FAIL: steps 8-9 git commands without cd <worktree> &&:"
  echo "$bare89"
  fails=$((fails + 1))
else
  echo "ok: steps 8-9 git commands that touch the branch start with cd <worktree> &&"
  pass=$((pass + 1))
fi
expect "step 9's CI-fix amend and push run inside the worktree" "$s89" \
  'cd <worktree> && git commit --amend --no-edit' 'cd <worktree> && git push --force-with-lease'
expect "step 7 derives <worktree> from the given path, never from ." "$step7" \
  'never from `.`'
expect "7b's second amend includes the review log and new files" "$s7b" \
  'docs/codex-review/issue-<N>.md'

prompt="$(section "$par" '^Prompt for each subagent' '^After spawning')"
need_section "parallel prompt" "$prompt"
expect "parallel prompt: confirm the worktree before any review" "$prompt" \
  'git rev-parse --show-toplevel' 'before any review' 'cd <worktree> && realpath .'
reject "parallel prompt: no command substitution (a permission prompt)" "$prompt" \
  '$('
expect "parallel prompt: defers to step 7 for codex amend and --base" "$prompt" \
  'step 7b'
expect "parallel prompt: a clean result needs proof of targeting" "$prompt" \
  'files it reviewed'
expect "parallel prompt: run /code-review against <worktree> explicitly" "$prompt" \
  '`/code-review`' 'explicit target'
expect "parallel prompt: check findings are in the issue's diff" "$prompt" \
  'git diff --name-only origin/master...HEAD' 'discard'
expect "parallel prompt: unchanged callers the diff breaks still count" "$prompt" \
  'caller of a changed function'
expect "parallel prompt: re-run once, then stop and report" "$prompt" \
  're-run once' 'NEEDS USER DECISION'
expect "parallel prompt: names the merge-base diff" "$prompt" \
  'two-dot'
expect "parallel prompt: fetch before building the list" "$prompt" \
  'cd <worktree> && git fetch origin'
expect "parallel prompt: every command, git included, runs inside the worktree" "$prompt" \
  'every git, test and review command'
expect "parallel prompt: follow-up fixes stage by name before amending" "$prompt" \
  'cd <worktree> && git add <paths>'
expect "parallel prompt: follow-up amend, push and rebase run inside the worktree" "$prompt" \
  'cd <worktree> && git commit --amend --no-edit' 'cd <worktree> && git push --force-with-lease' \
  'cd <worktree> && git fetch origin && git rebase origin/master'
if [[ -n "$(bare_cmds "$prompt")" ]]; then
  echo "FAIL: parallel prompt has git commands without cd <worktree> &&:"
  bare_cmds "$prompt"
  fails=$((fails + 1))
else
  echo "ok: parallel prompt's git commands all start with cd <worktree> &&"
  pass=$((pass + 1))
fi
expect "parallel prompt: no-file-names fallback" "$prompt" \
  'names no files'
expect "parallel prompt: list untracked files too" "$prompt" \
  'git ls-files --others --exclude-standard'
expect "parallel prompt: run every review command inside the worktree" "$prompt" \
  'cd <worktree> &&'
expect "parallel prompt: run codex review from the worktree root" "$prompt" \
  '`codex review`' "\`<worktree>\`'s root"

# Issue #175: review tools must not leave edits behind in the worktree.
guard='.claude/skills/fix-github-issue/review-guard.sh'
expect "step 7 snapshots the tree before each review pass" "$step7" \
  "cd <worktree> && $guard snapshot"
expect "step 7 checks for stray edits after each review pass" "$step7" \
  "cd <worktree> && $guard check --save-to"
expect "step 7 says stray edits are reported and never committed" "$step7" \
  'never commit' 'report'
expect "step 7 re-runs the pinned pub get after a restored pubspec.lock" "$step7" \
  'gitignored' 'flutter-pinned.sh pub get'
expect "step 7 takes the snapshot after any amend, right before the review" "$step7" \
  'after any amend'
expect "7a gives the pinned Flutter path as run from citta/" "$s7a" \
  '`../scripts/flutter-pinned.sh` from `citta/`'
expect "7a wraps /code-review in the guard" "$s7a" \
  'review-guard.sh snapshot' 'review-guard.sh check'
expect "7a tells /code-review not to edit and to use the pinned Flutter" "$s7a" \
  'not to edit' 'flutter-pinned.sh'
expect "7b wraps codex in the guard" "$s7b" \
  'review-guard.sh snapshot' 'review-guard.sh check'
expect "7b runs codex read-only on both review forms" "$s7b" \
  'codex review -c sandbox_mode=read-only --uncommitted' \
  'codex review -c sandbox_mode=read-only --base origin/master'
reject "7b has no codex review without the read-only sandbox" "$s7b" \
  'codex review --uncommitted'
reject "7b has no --base codex review without the read-only sandbox" "$s7b" \
  'codex review --base'
expect "parallel prompt: guard every review pass" "$prompt" \
  'review-guard.sh snapshot' 'review-guard.sh check' 'never commit'
expect "step 7 waits for a background review's final result before check" "$step7" \
  'final result'
expect "parallel prompt: check waits for the final result" "$prompt" \
  'final result has arrived'
expect "parallel prompt: exit 1 stops, restored lock needs pinned pub get" "$prompt" \
  'Exit 1 means it stopped' 'flutter-pinned.sh pub get` in `citta/` again'
expect "parallel prompt: codex runs read-only" "$prompt" \
  'sandbox_mode=read-only'

echo "$pass passed, $fails failed"
[[ $fails -eq 0 ]]
