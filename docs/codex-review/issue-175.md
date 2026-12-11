# Codex review — issue #175

## Review: issue #175 — Skills: codex review leaves stray edits (pubspec.lock re-resolve, analyzer excludes) in issue worktrees

## Findings

- None. `codex review -c sandbox_mode=read-only --uncommitted` reported no
  correctness issues in the guard script, its tests or the skill text.
- While reviewing, codex tried to run `test-review-guard.sh`, and the
  read-only sandbox stopped it (`mkdir: Read-only file system`). That is the
  intended effect of this change. It also showed that the test script carried
  on with an empty temp root when `mktemp` failed, so the script now exits
  with `FAIL: cannot create a temp dir` instead.

## Verification

- The codex session log in `~/.codex/sessions` for this run records
  `sandbox_policy: {"type": "read-only"}`. Earlier issue-worktree reviews
  (#108, #134) ran under `workspace-write`, the default for a trusted
  project. In those runs codex ran bare `flutter test`/`flutter analyze` on
  the machine's default Flutter, which is how `citta/pubspec.lock` got
  re-resolved.
- `review-guard.sh snapshot`/`check` wrapped every `/code-review` pass and
  the codex pass. All of them reported clean, so no review tool left stray
  edits in this worktree.
- Six `/code-review` passes led to these guard fixes:
  - It refuses to restore when HEAD or the branch moved.
  - Each pass saves its evidence in a new subdir, with separate `files/`,
    `patches/` and `displaced/` trees.
  - It keeps file modes and symlinks, binary content, and untracked nested
    repos.
  - It handles a file replaced by a directory and a directory replaced by a
    file.
  - It uses literal pathspecs.
  - The snapshot is atomic.
  - It re-lists after a stray `.gitignore` is moved aside.
  - It handles `git add -N` entries.
  - It catches staged-only changes.
  - It needs bash 4.4.
  - It checks where the save dir is.
- `test-review-guard.sh`: 121 passed. `test-review-targeting.sh`: 75 passed.
- Pinned `flutter analyze`: no issues. Pinned `flutter test`: all passed.
