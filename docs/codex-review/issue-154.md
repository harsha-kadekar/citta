# Codex review — issue #154

## Review: issue #154 — Skills: point /code-review and codex at the issue's own worktree, not the current directory

## Findings

Codex ran six rounds (`codex review --uncommitted`, from the worktree root),
after the `/code-review` passes described below. Each time, its diff stat
covered exactly this issue's files: the two `SKILL.md` files, the new
`test-review-targeting.sh` and this log.

- Round 1: none.
- Round 2 (P1, two findings): step 9's CI-fix amend and push, and the parallel
  prompt's PR EVENT amend, push and conflict rebase, lacked the `cd <worktree> &&`
  prefix. A directory reset could then amend or push the wrong checkout. Fixed.
- Round 3 (P1): the parallel prompt's item 3 amend and push lacked the prefix.
  Fixed.
- Round 3 (P2): "a pre-review `--amend` with nothing new staged exits nonzero".
  Not a bug. In a scratch repo, `git commit --amend --no-edit` on a non-empty
  commit with nothing staged exits 0. No change.
- Round 4 (P1): step 8's amend, push, squash and diff examples lacked the
  prefix. Fixed.
- Round 5 (P1): the parallel prompt's changed-file-list commands and its
  `git push -u` lacked the prefix. Fixed.
- Round 6 (P3): "the script isn't executable". It is (mode 100755). Codex saw
  it as an untracked file. No change.

## Verification

- Every fix above has an assertion in
  `.claude/skills/fix-github-issue/test-review-targeting.sh`. Each was seen
  failing before its fix and passing after. The bare-command checks for steps
  8–9 and the parallel prompt also fail on the original skill text.
- Before codex, `/code-review` ran eleven rounds, each pointed explicitly at the
  worktree. Every finding was about this issue's files, so no round was
  mis-targeted. They led to:
  - A worktree check that needs no permission prompt:
    `cd <worktree> && realpath . && git rev-parse --show-toplevel`.
  - A `cd <worktree> &&` prefix on every git, review and test command, because
    the shell's directory can reset between commands.
  - A fetch, then a changed-file list built from the merge base, untracked
    files included and stray files excluded.
  - A mixed-result rule: keep in-scope findings, discard only when none relate
    to the diff, re-run once, then stop and report.
  - The rule that the worktree check is what proves a clean result.
  - `--no-edit` amends (staged by name) before and after `codex review --base`.
  - The same rules in the parallel skill's subagent prompt.
- Checked: codex 0.155.1's `--base` prompt computes the merge base and runs
  `git diff <merge-base>`, so master's newer commits stay out of the review.
- `test-review-targeting.sh`: 58 passed, 0 failed.
- `flutter test` and `flutter analyze` (3.44.5): all tests pass, no issues.
