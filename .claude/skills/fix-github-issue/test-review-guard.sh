#!/usr/bin/env bash
# Tests for review-guard.sh (issue #175). Needs only bash, git and coreutils.
#
# Usage: test-review-guard.sh            (tests the review-guard.sh next to this file)
#        GUARD_SCRIPT=<path> test-review-guard.sh
#
# Each scenario builds a throwaway git repo, makes the "agent's own" edits,
# takes a snapshot, simulates what a review tool might do to the tree, then
# runs `check` and asserts on its exit code, output and the restored tree.

set -u
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
script="${GUARD_SCRIPT:-$here/review-guard.sh}"
root="$(mktemp -d "${TMPDIR:-/tmp}/test-review-guard.XXXXXX")" || { echo "FAIL: cannot create a temp dir"; exit 1; }
trap 'rm -rf "$root"' EXIT

pass=0; fail=0
scenario=""; repo=""; save=""; out=""; code=0

ok() { echo "ok: $scenario: $1"; pass=$((pass + 1)); }
bad() { echo "FAIL: $scenario: $1"; fail=$((fail + 1)); }

# begin <name>: a fresh repo with three committed files, one with a space.
begin() {
  scenario="$1"
  repo="$root/$scenario/repo"; save="$root/$scenario/save"
  mkdir -p "$repo/citta/sub dir"
  git -C "$repo" init -q
  git -C "$repo" config user.email t@example.invalid
  git -C "$repo" config user.name test
  git -C "$repo" config commit.gpgsign false
  printf 'clock 1.1.2\nintl 0.20.2\n' > "$repo/citta/pubspec.lock"
  printf 'include: lints\n' > "$repo/citta/analysis_options.yaml"
  printf 'one\n' > "$repo/citta/sub dir/b c.txt"
  git -C "$repo" add -A
  git -C "$repo" commit -qm init
}

# guard <args...>: runs the guard from the repo root, capturing output + code.
guard() {
  out="$(cd "$repo" && "$script" "$@" 2>&1)"
  code=$?
}

expect_code() {
  if [[ "$code" -eq "$1" ]]; then ok "exit $1"; else bad "exit $code, want $1; output: $out"; fi
}
expect_out() {
  if grep -qF -- "$1" <<<"$out"; then ok "output has: $1"; else bad "output lacks: $1; output: $out"; fi
}
# expect_file <path-in-repo> <content>
expect_file() {
  local got
  got="$(cat "$repo/$1" 2>/dev/null)" || { bad "$1 missing"; return; }
  if [[ "$got" == "$2" ]]; then ok "$1 is as expected"; else bad "$1 is '$got', want '$2'"; fi
}
expect_absent() {
  if [[ -e "$repo/$1" ]]; then bad "$1 still exists"; else ok "$1 is gone"; fi
}
expect_status() {
  local got
  got="$(git -C "$repo" status --porcelain=v1 --untracked-files=all)"
  if [[ "$got" == "$1" ]]; then ok "git status as expected"; else bad "git status is '$got', want '$1'"; fi
}
# expect_saved <glob-under-save> <fixed-string>: a saved file holds the string.
expect_saved() {
  local f
  while IFS= read -r -d '' f; do
    if grep -qF -- "$2" "$f"; then ok "saved $1 has: $2"; return; fi
  done < <(find "$save" -type f -path "$save/$1" -print0 2>/dev/null; find "$save" -type f -path "$save/*/$1" -print0 2>/dev/null)
  bad "nothing saved under $1 with: $2"
}

# Nothing changes during the review.
begin clean
printf 'agent edit\n' > "$repo/citta/analysis_options.yaml"
guard snapshot; expect_code 0
guard check --save-to "$save"; expect_code 0
expect_out 'clean'
expect_file citta/analysis_options.yaml 'agent edit'
if [[ -z "$(ls -A "$save" 2>/dev/null)" ]]; then ok "nothing saved"; else bad "saved files on a clean run"; fi

# A review tool re-resolves a clean tracked file (the pubspec.lock case).
begin lock-reresolve
guard snapshot; expect_code 0
printf 'clock 1.1.3\nintl 0.20.3\nlisten 1.0.1\n' > "$repo/citta/pubspec.lock"
guard check --save-to "$save"; expect_code 3
expect_out 'citta/pubspec.lock'
expect_file citta/pubspec.lock $'clock 1.1.2\nintl 0.20.2'
expect_saved '*/citta/pubspec.lock.patch' '+listen 1.0.1'
expect_status ''

# A file the agent already edited gets a stray block on top (analysis_options).
begin on-top-of-agent-edit
printf 'include: lints\nagent line\n' > "$repo/citta/analysis_options.yaml"
guard snapshot
printf 'analyzer:\n  exclude:\n    - build/**\ninclude: lints\nagent line\n' > "$repo/citta/analysis_options.yaml"
guard check --save-to "$save"; expect_code 3
expect_out 'citta/analysis_options.yaml'
expect_file citta/analysis_options.yaml $'include: lints\nagent line'
expect_saved '*/citta/analysis_options.yaml.patch' '+    - build/**'
expect_status ' M citta/analysis_options.yaml'

# A review tool reverts the agent's own edit: the agent's version comes back.
begin reverted-agent-edit
printf 'agent edit\n' > "$repo/citta/analysis_options.yaml"
guard snapshot
git -C "$repo" checkout -q -- citta/analysis_options.yaml
guard check --save-to "$save"; expect_code 3
expect_file citta/analysis_options.yaml 'agent edit'

# A new untracked file is moved aside, never deleted; the agent's own stays.
begin untracked
printf 'mine\n' > "$repo/citta/new_test.dart"
guard snapshot
printf 'stray\n' > "$repo/citta/stray.txt"
guard check --save-to "$save"; expect_code 3
expect_out 'citta/stray.txt'
expect_absent citta/stray.txt
expect_saved '*/citta/stray.txt' 'stray'
expect_file citta/new_test.dart 'mine'

# A tracked file deleted during the review comes back.
begin deleted
guard snapshot
rm "$repo/citta/sub dir/b c.txt"
guard check --save-to "$save"; expect_code 3
expect_out 'citta/sub dir/b c.txt'
expect_file 'citta/sub dir/b c.txt' 'one'
expect_status ''

# A path with a space, modified during the review.
begin space-in-name
guard snapshot
printf 'two\n' > "$repo/citta/sub dir/b c.txt"
guard check --save-to "$save"; expect_code 3
expect_file 'citta/sub dir/b c.txt' 'one'
expect_saved '*/citta/sub dir/b c.txt.patch' '+two'

# Something staged during the review: the index is put back too.
begin staged
printf 'agent edit\n' > "$repo/citta/analysis_options.yaml"
guard snapshot
printf 'two\n' > "$repo/citta/sub dir/b c.txt"
printf 'new\n' > "$repo/citta/added.txt"
git -C "$repo" add -A
guard check --save-to "$save"; expect_code 3
expect_out 'index'
expect_status ' M citta/analysis_options.yaml'
expect_file 'citta/sub dir/b c.txt' 'one'

# The agent's staged edits survive a clean pass.
begin staged-agent-edit
printf 'agent edit\n' > "$repo/citta/analysis_options.yaml"
git -C "$repo" add citta/analysis_options.yaml
guard snapshot
guard check --save-to "$save"; expect_code 0
expect_status 'M  citta/analysis_options.yaml'

# Errors: check without a snapshot, unknown subcommand, save dir inside the tree.
begin errors
guard check --save-to "$save"; expect_code 1
expect_out 'snapshot'
guard frobnicate; expect_code 1
guard snapshot
guard check --save-to "$repo/citta/saved"; expect_code 1
if [[ -e "$repo/citta/saved" ]]; then bad "created a save dir inside the tree"; else ok "no save dir inside the tree"; fi

# The snapshot is used once: a second check needs a fresh snapshot.
begin one-shot
guard snapshot
guard check --save-to "$save"; expect_code 0
guard check --save-to "$save"; expect_code 1

# Without --save-to, stray edits go under the git dir (inside .git here).
begin default-save
guard snapshot
printf 'x\n' > "$repo/citta/pubspec.lock"
guard check; expect_code 3
expect_out "$repo/.git/review-guard/stray-"
expect_status ''

# A commit made during the review: refuse to restore anything (exit 1).
begin committed
guard snapshot
printf 'stray\n' > "$repo/citta/pubspec.lock"
git -C "$repo" commit -qam stray
guard check --save-to "$save"; expect_code 1
expect_out 'HEAD'
expect_file citta/pubspec.lock 'stray'
expect_status ''

# A branch switch during the review: also refused.
begin switched
guard snapshot
git -C "$repo" checkout -qb other
guard check --save-to "$save"; expect_code 1
expect_out 'branch'

# Two passes with the same --save-to keep both passes' evidence.
begin reuse-save
guard snapshot
printf 'x\n' > "$repo/citta/n"
guard check --save-to "$save"; expect_code 3
guard snapshot
printf 'y\n' > "$repo/citta/n"
guard check --save-to "$save"; expect_code 3
expect_saved '*/citta/n' 'x'
expect_saved '*/citta/n' 'y'

# A mode-only change to the agent's new script is caught, and restore keeps 755.
begin mode-only
printf '#!/bin/sh\n' > "$repo/citta/run.sh"; chmod 755 "$repo/citta/run.sh"
guard snapshot
chmod 644 "$repo/citta/run.sh"
guard check --save-to "$save"; expect_code 3
if [[ -x "$repo/citta/run.sh" ]]; then ok "run.sh is executable again"; else bad "run.sh lost its executable bit"; fi
guard snapshot
printf 'echo hi\n' >> "$repo/citta/run.sh"
guard check --save-to "$save"; expect_code 3
if [[ -x "$repo/citta/run.sh" ]]; then ok "restored run.sh kept 755"; else bad "restored run.sh is not executable"; fi

# An agent-edited file replaced by a directory: the directory is moved aside.
begin file-to-dir-agent
printf 'agent edit\n' > "$repo/citta/analysis_options.yaml"
guard snapshot
rm "$repo/citta/analysis_options.yaml"; mkdir "$repo/citta/analysis_options.yaml"
printf 'inside\n' > "$repo/citta/analysis_options.yaml/x"
guard check --save-to "$save"; expect_code 3
expect_file citta/analysis_options.yaml 'agent edit'
expect_saved '*/x' 'inside'

# A clean tracked file replaced by a directory: HEAD's file comes back.
begin file-to-dir-clean
guard snapshot
rm "$repo/citta/pubspec.lock"; mkdir "$repo/citta/pubspec.lock"
printf 'inside\n' > "$repo/citta/pubspec.lock/x"
guard check --save-to "$save"; expect_code 3
expect_file citta/pubspec.lock $'clock 1.1.2\nintl 0.20.2'
expect_status ''

# A relative --save-to is taken from the caller's directory.
begin relative-save
guard snapshot
printf 'x\n' > "$repo/citta/pubspec.lock"
out="$(cd "$repo/citta" && "$script" check --save-to ../../rel-save 2>&1)"; code=$?
expect_code 3
if [[ -d "$root/$scenario/rel-save" ]]; then ok "saved next to the repo"; else bad "relative save dir resolved elsewhere: $out"; fi

# The worktree root itself is refused as a save dir.
begin save-is-root
guard snapshot
printf 'x\n' > "$repo/citta/pubspec.lock"
guard check --save-to "$repo"; expect_code 1
if [[ -e "$repo/stray" ]]; then bad "wrote into the worktree"; else ok "nothing written into the worktree"; fi

# A binary file changed during the review: the stray bytes are kept.
begin binary
printf 'a\0b' > "$repo/citta/b.bin"; git -C "$repo" add citta/b.bin; git -C "$repo" commit -qm bin
guard snapshot
printf 'STRAY\0z' > "$repo/citta/b.bin"
guard check --save-to "$save"; expect_code 3
expect_saved '*/citta/b.bin' 'STRAY'
expect_status ''

# An agent's relative symlink is not a stray edit; a retargeted one is.
begin symlink
ln -s pubspec.lock "$repo/citta/link"
guard snapshot
guard check --save-to "$save"; expect_code 0
guard snapshot
rm "$repo/citta/link"; ln -s analysis_options.yaml "$repo/citta/link"
guard check --save-to "$save"; expect_code 3
if [[ "$(readlink "$repo/citta/link")" == pubspec.lock ]]; then ok "link points back at pubspec.lock"; else bad "link points at $(readlink "$repo/citta/link")"; fi

# A snapshot that fails partway leaves no snapshot for check to trust.
begin partial-snapshot
printf 'mine\n' > "$repo/citta/a_mine.txt"
printf 'secret\n' > "$repo/citta/z_unreadable.txt"; chmod 000 "$repo/citta/z_unreadable.txt"
guard snapshot; expect_code 1
chmod 644 "$repo/citta/z_unreadable.txt"
guard check --save-to "$save"; expect_code 1
expect_out 'no snapshot'

# A file hidden by a stray .gitignore is still found once that is moved aside.
begin ignore-trick
guard snapshot
printf 'scratch.txt\n' > "$repo/.gitignore"
printf 'stray\n' > "$repo/scratch.txt"
guard check --save-to "$save"; expect_code 3
expect_absent .gitignore
expect_absent scratch.txt
expect_saved '*/scratch.txt' 'stray'

# The snapshot dir is refused as a save dir (check would delete it).
begin save-in-snap
guard snapshot
printf 'x\n' > "$repo/citta/pubspec.lock"
guard check --save-to "$repo/.git/review-guard/snap/out"; expect_code 1

# A save dir that is a symlink into the worktree is refused.
begin save-symlink
mkdir -p "$root/$scenario"; ln -s "$repo" "$root/$scenario/link"
guard snapshot
printf 'x\n' > "$repo/citta/pubspec.lock"
guard check --save-to "$root/$scenario/link"; expect_code 1

# A stray file whose name has glob characters doesn't touch a file it matches.
begin glob-name
printf 'one\n' > "$repo/citta/ab.txt"; printf 'one\n' > "$repo/citta/a[b].txt"
git -C "$repo" add -A; git -C "$repo" commit -qm glob
printf 'mine\n' > "$repo/citta/ab.txt"
guard snapshot
printf 'stray\n' > "$repo/citta/a[b].txt"
guard check --save-to "$save"; expect_code 3
expect_file citta/ab.txt 'mine'
expect_file 'citta/a[b].txt' 'one'

# An untracked nested repo is snapshotted and guarded as a whole.
begin nested-repo
mkdir -p "$repo/nested"; git -C "$repo/nested" init -q; printf 'n\n' > "$repo/nested/f"
guard snapshot; expect_code 0
guard check --save-to "$save"; expect_code 0
guard snapshot
printf 'stray\n' > "$repo/nested/f"
guard check --save-to "$save"; expect_code 3
expect_file nested/f 'n'

# A parent directory replaced by a file: the file goes aside, the tree comes back.
begin parent-to-file
printf 'agent edit\n' > "$repo/citta/sub dir/b c.txt"
guard snapshot
rm -r "$repo/citta/sub dir"; printf 'blocker\n' > "$repo/citta/sub dir"
guard check --save-to "$save"; expect_code 3
expect_file 'citta/sub dir/b c.txt' 'agent edit'
expect_saved '*/displaced/citta/sub dir' 'blocker'

# A deleted agent-edited file is reported as deleted.
begin deleted-agent-edit
printf 'agent edit\n' > "$repo/citta/analysis_options.yaml"
guard snapshot
rm "$repo/citta/analysis_options.yaml"
guard check --save-to "$save"; expect_code 3
expect_out 'deleted'
expect_file citta/analysis_options.yaml 'agent edit'

# Nested stray .gitignore files hiding each other, more than five deep.
begin deep-ignores
guard snapshot
d="$repo"
for i in 1 2 3 4 5 6 7; do
  printf 'h%s\n' "$i" > "$d/.gitignore"; mkdir -p "$d/h$i"; d="$d/h$i"
done
printf 'deep\n' > "$d/stray.txt"
guard check --save-to "$save"; expect_code 3
if [[ -z "$(find "$repo" -name stray.txt)" ]]; then ok "the deepest stray file is gone"; else bad "the deepest stray file is still there"; fi

# The agent's intent-to-add file stays intent-to-add after an index restore.
begin intent-to-add
printf 'new\n' > "$repo/citta/new.txt"; git -C "$repo" add -N citta/new.txt
guard snapshot
printf 'other\n' > "$repo/citta/other.txt"; git -C "$repo" add citta/other.txt
guard check --save-to "$save"; expect_code 3
expect_status ' A citta/new.txt'

# A tool's own intent-to-add entry is removed with its file.
begin tool-intent-to-add
guard snapshot
printf 'n\n' > "$repo/citta/n.txt"; git -C "$repo" add -N citta/n.txt
guard check --save-to "$save"; expect_code 3
expect_status ''

# A tool dropping the agent's intent-to-add entry is caught and undone.
begin dropped-intent-to-add
printf 'm\n' > "$repo/citta/m.txt"; git -C "$repo" add -N citta/m.txt
guard snapshot
git -C "$repo" rm -q --cached citta/m.txt
guard check --save-to "$save"; expect_code 3
expect_status ' A citta/m.txt'

# A clean tracked directory replaced by a file: restored, and check finishes.
begin dir-to-file
guard snapshot
rm -r "$repo/citta/sub dir"; printf 'tool\n' > "$repo/citta/sub dir"
guard check --save-to "$save"; expect_code 3
expect_file 'citta/sub dir/b c.txt' 'one'
expect_saved '*/citta/sub dir' 'tool'
expect_status ''

# A staged-only agent change (working copy back at HEAD) is not misreported
# as a stray index change when the tool then edits the file.
begin staged-only
printf 'staged\n' > "$repo/citta/pubspec.lock"; git -C "$repo" add citta/pubspec.lock
git -C "$repo" show HEAD:citta/pubspec.lock > "$repo/citta/pubspec.lock"
guard snapshot
printf 'tool\n' > "$repo/citta/pubspec.lock"
guard check --save-to "$save"; expect_code 3
if grep -qF 'stray index change' <<<"$out"; then bad "reported a stray index change"; else ok "no stray index change reported"; fi
expect_status 'MM citta/pubspec.lock'

# A repo file named like another's patch doesn't overwrite that patch.
begin patch-name-collision
printf 'f\n' > "$repo/foo"; printf 'p\n' > "$repo/foo.patch"
git -C "$repo" add -A; git -C "$repo" commit -qm foo
guard snapshot
printf 'f2\n' > "$repo/foo"; printf 'p2\n' > "$repo/foo.patch"
guard check --save-to "$save"; expect_code 3
expect_saved 'patches/foo.patch' '+f2'
expect_saved 'files/foo.patch' 'p2'

# A parent directory swapped for a symlink to an identical copy is caught.
begin parent-symlink
printf 'agent edit\n' > "$repo/citta/sub dir/b c.txt"
guard snapshot
cp -a "$repo/citta/sub dir" "$root/$scenario/copy"; rm -r "$repo/citta/sub dir"
ln -s "$root/$scenario/copy" "$repo/citta/sub dir"
guard check --save-to "$save"; expect_code 3
if [[ -L "$repo/citta/sub dir" ]]; then bad "sub dir is still a symlink"; else ok "sub dir is a directory again"; fi
expect_file 'citta/sub dir/b c.txt' 'agent edit'

# Run from a subdirectory, the guard still covers the whole tree.
begin from-subdir
guard snapshot
printf 'x\n' > "$repo/citta/pubspec.lock"
out="$(cd "$repo/citta/sub dir" && "$script" check --save-to "$save" 2>&1)"; code=$?
expect_code 3
expect_file citta/pubspec.lock $'clock 1.1.2\nintl 0.20.2'

echo
echo "$pass passed, $fail failed"
(( fail == 0 ))
