#!/usr/bin/env bash
# Catches edits a review tool leaves behind in a worktree (issue #175).
#
# Usage, from anywhere inside the worktree:
#   review-guard.sh snapshot                  right before a /code-review or codex pass
#   review-guard.sh check [--save-to <dir>]   right after it
#
# `snapshot` records HEAD, the branch, the index and a copy of every file that
# differs from HEAD or is untracked (ignored files are left out), under this
# worktree's own git dir, so it never shows up as an untracked file in the tree.
#
# `check` compares the tree with that snapshot and puts back anything that
# changed since: a modified or deleted file returns to its snapshot state (the
# agent's own edits, or HEAD for a file that was clean), a new untracked file
# (or a directory where a file belongs) is moved into the save dir, never
# deleted, and a changed index is reset to the snapshot's. Every stray change
# is saved first, in a new subdir of <dir> (default: the git dir's
# review-guard/): the stray file itself as files/<path>, a
# patches/<path>.patch, and displaced/<path> for a file or directory found
# where the other belongs. Each is listed on stdout. Never commit them: report them. A commit, reset or
# branch switch during the review is not undone: check stops with exit 1
# before touching anything. The snapshot is used up by a finished `check`;
# take a new one per pass.
#
# Putting the index back (only done when it changed during the review) uses
# read-tree, so assume-unchanged and skip-worktree flags are not kept.
#
# Exit codes: 0 nothing changed, 3 stray edits found and put back,
# 1 usage error or failure (the tree may be only partly restored).
#
# Don't edit, commit or amend between `snapshot` and `check`: such an edit
# counts as stray and is put back (it is kept in the save dir), and a moved
# HEAD stops `check`.

set -uo pipefail
unset CDPATH
# Paths are file names, never patterns: `a[b].txt` must not also match ab.txt.
export GIT_LITERAL_PATHSPECS=1

die() {
  echo "review-guard: $*" >&2
  exit 1
}

# mapfile -d, local -A and empty arrays under set -u need bash 4.4.
if (( BASH_VERSINFO[0] < 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] < 4) )); then
  die "needs bash 4.4 or newer (this is $BASH_VERSION)"
fi

usage() {
  die "usage: review-guard.sh snapshot | check [--save-to <dir>]"
}

caller_dir="$(pwd)"
top="$(git rev-parse --show-toplevel 2>/dev/null)" || die "not inside a git worktree"
gitdir="$(git rev-parse --absolute-git-dir)" || die "cannot find the git dir"
cd "$top" || die "cannot cd to $top"
top_real="$(pwd -P)"
guard_dir="$gitdir/review-guard"
snap="$guard_dir/snap"

# Plain, byte-exact diffs whatever the user's git config says.
gdiff() { git -c core.quotePath=false diff --no-color --no-ext-diff --no-textconv --binary --no-renames "$@"; }

# list_dirty <file>: NUL-separated paths whose working copy or index entry
# differs from HEAD (deletions included), then untracked ones, each once and
# without the trailing slash git gives an untracked nested repo. Fails if git
# fails.
list_dirty() {
  local raw
  raw="$(mktemp "$guard_dir/list.XXXXXX")" || return 1
  { git diff --name-only --no-renames -z HEAD -- &&
      git diff --cached --name-only --no-renames -z HEAD -- &&
      git ls-files --others --exclude-standard -z; } > "$raw" || { rm -f "$raw"; return 1; }
  local x
  local -A listed=()
  : > "$1"
  while IFS= read -r -d '' x; do
    x="${x%/}"
    [[ -n "${listed[$x]:-}" ]] && continue
    listed[$x]=1
    printf '%s\0' "$x" >> "$1"
  done < "$raw"
  rm -f "$raw"
}

contains() { # contains <needle> <list...>
  local n="$1" x
  shift
  for x in "$@"; do [[ "$x" == "$n" ]] && return 0; done
  return 1
}

exists() { [[ -e "$1" || -L "$1" ]]; }

# same_file <a> <b>: both symlinks to the same target, both directories
# (an untracked nested repo) with the same contents, or both regular files
# with the same content and executable bit (the only mode git tracks).
same_file() {
  if [[ -L "$1" || -L "$2" ]]; then
    [[ -L "$1" && -L "$2" && "$(readlink -- "$1")" == "$(readlink -- "$2")" ]]
  elif [[ -d "$1" || -d "$2" ]]; then
    [[ -d "$1" && -d "$2" ]] && git diff --no-index --quiet -- "$1" "$2" > /dev/null 2>&1
  else
    [[ -f "$1" && -f "$2" ]] && cmp -s -- "$1" "$2" &&
      { [[ -x "$1" && -x "$2" ]] || [[ ! -x "$1" && ! -x "$2" ]]; }
  fi
}

snapshot() {
  [[ $# -eq 0 ]] || usage
  # Built in a temp dir and renamed into place only when complete, so a
  # snapshot that fails partway never looks valid to `check`.
  local tmp="$guard_dir/snap.tmp"
  rm -rf "$snap" "$tmp" || die "cannot clear the old snapshot"
  mkdir -p "$tmp/files" || die "cannot create $tmp"
  git write-tree > "$tmp/index-tree" ||
    die "cannot record the index (unresolved merge conflicts?)"
  # The full entry list too: write-tree leaves intent-to-add entries out.
  git ls-files -s -z > "$tmp/index-list" || die "cannot list the index"
  # Intent-to-add entries (`git add -N`) are in the index but not in the
  # tree write-tree makes, so a read-tree in `check` would drop them.
  local -A in_tree=()
  local q
  while IFS= read -r -d '' q; do in_tree[$q]=1; done < <(git ls-tree -r -z --name-only "$(cat "$tmp/index-tree")")
  : > "$tmp/intent-to-add"
  while IFS= read -r -d '' q; do
    [[ -n "${in_tree[$q]:-}" ]] || printf '%s\0' "$q" >> "$tmp/intent-to-add"
  done < <(git ls-files -z --cached)
  git rev-parse --verify -q HEAD > "$tmp/head" || die "cannot read HEAD"
  git symbolic-ref -q HEAD > "$tmp/branch"   # empty when detached
  list_dirty "$tmp/list" || die "cannot list changed files"
  local paths p
  mapfile -d '' paths < "$tmp/list"
  : > "$tmp/present"
  : > "$tmp/absent"
  for p in "${paths[@]}"; do
    if exists "$p"; then
      mkdir -p "$tmp/files/$(dirname -- "$p")" &&
        cp -a -- "$p" "$tmp/files/$p" || die "cannot copy $p"
      printf '%s\0' "$p" >> "$tmp/present"
    else
      printf '%s\0' "$p" >> "$tmp/absent"
    fi
  done
  mv -- "$tmp" "$snap" || die "cannot finish the snapshot"
  echo "review-guard: snapshot of ${#paths[@]} changed path(s) taken"
}

check() {
  local save=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --save-to) [[ $# -ge 2 ]] || usage; save="$2"; shift 2 ;;
      *) usage ;;
    esac
  done
  [[ -f "$snap/index-tree" ]] ||
    die "no snapshot: run 'review-guard.sh snapshot' before the review"

  # A commit or branch switch can't be undone by restoring files: stop
  # before touching anything and leave it to a person.
  local head_now branch_now
  head_now="$(git rev-parse --verify -q HEAD)" || die "cannot read HEAD"
  branch_now="$(git symbolic-ref -q HEAD)"
  if [[ "$head_now" != "$(cat "$snap/head")" ]]; then
    die "HEAD moved during the review ($(cat "$snap/head") -> $head_now): a commit, reset or checkout happened. Nothing was restored; inspect 'git log' and 'git status' by hand"
  fi
  if [[ "$branch_now" != "$(cat "$snap/branch")" ]]; then
    die "the checked-out branch changed during the review ('$(cat "$snap/branch")' -> '$branch_now'). Nothing was restored; inspect 'git status' by hand"
  fi

  # The save dir must be outside the tree (the git dir is fine, but not the
  # snapshot, which is deleted at the end), or it becomes a stray file itself.
  [[ -n "$save" ]] || save="$guard_dir"
  [[ "$save" == /* ]] || save="$caller_dir/$save"
  local save_parent
  save_parent="$(cd "$(dirname -- "$save")" 2>/dev/null && pwd -P)" ||
    die "parent of the save dir does not exist: $save"
  save="$save_parent/$(basename -- "$save")"
  if [[ -d "$save" ]]; then
    save="$(cd "$save" && pwd -P)" || die "cannot resolve $save"
  fi
  local real_guard real_snap
  mkdir -p "$guard_dir" || die "cannot create $guard_dir"
  real_guard="$(cd "$guard_dir" && pwd -P)" || die "cannot resolve $guard_dir"
  real_snap="$real_guard/snap"
  case "$save/" in
    "$real_snap"/*) die "the save dir must not be inside the snapshot: $save" ;;
    "$real_guard"/*) ;;
    "$top_real"/*) die "the save dir must be outside the worktree: $save" ;;
  esac
  [[ -L "$save" ]] && die "the save dir must not be a symlink: $save"

  local present absent
  mapfile -d '' present < "$snap/present"
  mapfile -d '' absent < "$snap/absent"

  # Each pass saves into its own new subdir, so reusing --save-to never
  # overwrites an earlier pass's evidence. Created on first use.
  local found=0 out=""
  stash_dir() {
    if [[ -z "$out" ]]; then
      mkdir -p "$save" && out="$(mktemp -d "$save/stray-$(date +%Y%m%dT%H%M%S)-XXXXXX")" ||
        die "cannot create a save dir under $save"
    fi
    mkdir -p "$out/$(dirname -- "$1")" || die "cannot create $out"
  }
  # Evidence goes in three separate trees, so no repo path can overwrite
  # another's: files/<path> (what the tool left at <path>), displaced/<path>
  # (a file or directory that was in the way) and patches/<path>.patch.
  # move_aside <path> <tree> <what>: keep a stray file or dir as evidence.
  move_aside() {
    stash_dir "$2/$1"
    mv -- "$1" "$out/$2/$1" || die "cannot move $1 aside"
    echo "review-guard: stray $3: $1 (moved to $out/$2/$1)"
    found=1
  }
  # keep_copy <path>: copy what the tool left at <path> into the save dir.
  keep_copy() {
    stash_dir "files/$1"
    if exists "$1"; then cp -a -- "$1" "$out/files/$1" || die "cannot save $1"; fi
  }
  # clear_parents <path>: a file or symlink where one of <path>'s parent
  # directories belongs goes aside, so the path can be put back.
  clear_parents() {
    local d="$1" parts=()
    while [[ "$d" == */* ]]; do d="${d%/*}"; parts=("$d" "${parts[@]}"); done
    for d in "${parts[@]}"; do
      if [[ -L "$d" || ( -e "$d" && ! -d "$d" ) ]]; then
        move_aside "$d" displaced "file where a directory belongs"
      fi
    done
  }

  local p
  # A directory where a file belongs (a tool replaced the file) goes aside
  # whole before the file is put back.
  restore_path() {
    p="$1"
    if contains "$p" "${present[@]}"; then
      # The agent had changed this file: its snapshot copy belongs here.
      clear_parents "$p"
      exists "$p" && same_file "$snap/files/$p" "$p" && return
      local was="edited"
      exists "$p" || was="deleted"
      [[ -d "$p" && ! -L "$p" ]] && move_aside "$p" displaced directory
      keep_copy "$p"
      stash_dir "patches/$p"
      if [[ -f "$snap/files/$p" && ! -L "$snap/files/$p" ]]; then
        if [[ -f "$p" && ! -L "$p" ]]; then
          diff -u --label "a/$p" --label "b/$p" -- "$snap/files/$p" "$p" > "$out/patches/$p.patch"
        elif ! exists "$p"; then
          diff -u --label "a/$p" --label "b/$p" -- "$snap/files/$p" /dev/null > "$out/patches/$p.patch"
        fi
      fi
      rm -f -- "$p"
      mkdir -p "$(dirname -- "$p")" && cp -a -- "$snap/files/$p" "$p" ||
        die "cannot restore $p"
      if [[ "$was" == deleted ]]; then
        echo "review-guard: stray edit: $p was deleted (put back the agent's version)"
      else
        echo "review-guard: stray edit: $p (put back the agent's version; the tool's version is in $out/files/$p)"
      fi
      found=1
    elif contains "$p" "${absent[@]}"; then
      # The agent had deleted this file: it should still be gone.
      exists "$p" && move_aside "$p" files file
    elif [[ "$(git cat-file -t "HEAD:$p" 2>/dev/null)" == tree ]]; then
      # A directory in HEAD (a tool put a file there): its files are listed
      # on their own, and putting one back has already moved the file aside.
      [[ -d "$p" && ! -L "$p" ]] && return
      exists "$p" && move_aside "$p" displaced "file where a directory belongs"
    elif git cat-file -e "HEAD:$p" 2>/dev/null; then
      # Clean at snapshot time: HEAD's version belongs here.
      clear_parents "$p"
      [[ -d "$p" && ! -L "$p" ]] && move_aside "$p" displaced directory
      keep_copy "$p"
      stash_dir "patches/$p"
      gdiff HEAD -- "$p" > "$out/patches/$p.patch"
      git checkout -q HEAD -- "$p" || die "cannot restore $p"
      echo "review-guard: stray edit: $p (restored from HEAD; patch: $out/patches/$p.patch)"
      found=1
    else
      # New since the snapshot and not in HEAD: move it aside.
      exists "$p" && move_aside "$p" files "untracked file"
    fi
  }

  # Every path that was or is dirty, each once. Moving a stray .gitignore
  # aside can reveal files it hid, so list again until nothing new turns up
  # (each round handles new paths only, so this ends).
  local -A seen=()
  local now
  for p in "${present[@]}" "${absent[@]}"; do seen[$p]=1; restore_path "$p"; done
  while :; do
    list_dirty "$guard_dir/now" || die "cannot list changed files"
    mapfile -d '' now < "$guard_dir/now"
    local fresh=0
    for p in "${now[@]}"; do
      [[ -n "${seen[$p]:-}" ]] && continue
      seen[$p]=1
      fresh=1
      restore_path "$p"
    done
    [[ $fresh -eq 0 ]] && break
  done
  rm -f "$guard_dir/now"

  local then_tree now_tree
  then_tree="$(cat "$snap/index-tree")"
  now_tree="$(git write-tree)" || die "cannot read the index (unresolved merge conflicts?)"
  git ls-files -s -z > "$guard_dir/index-now" || die "cannot list the index"
  if [[ "$now_tree" != "$then_tree" ]] || ! cmp -s "$snap/index-list" "$guard_dir/index-now"; then
    stash_dir index.patch
    gdiff "$then_tree" "$now_tree" > "$out/index.patch"
    # Entry-level changes too (intent-to-add entries don't show in the patch).
    diff -u --label index-before --label index-after \
      <(tr '\0' '\n' < "$snap/index-list") <(tr '\0' '\n' < "$guard_dir/index-now") \
      > "$out/index-entries.diff"
    git read-tree "$then_tree" || die "cannot restore the index"
    local ita
    mapfile -d '' ita < "$snap/intent-to-add"
    for p in "${ita[@]}"; do
      if exists "$p"; then git add -N -- "$p" || die "cannot re-mark $p as intent-to-add"; fi
    done
    echo "review-guard: stray index change (staged during the review; index put back; patch: $out/index.patch, entries: $out/index-entries.diff)"
    found=1
  fi

  rm -f "$guard_dir/index-now"
  rm -rf "$snap"
  if [[ $found -eq 1 ]]; then
    echo "review-guard: stray edits found and put back; report them, never commit them"
    return 3
  fi
  echo "review-guard: clean (no edits during the review)"
  return 0
}

case "${1:-}" in
  snapshot) shift; snapshot "$@" ;;
  check) shift; check "$@" ;;
  *) usage ;;
esac
