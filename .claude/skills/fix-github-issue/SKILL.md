---
name: fix-github-issue
description: Research, plan, and fix a GitHub issue for the Citta project using TDD, then iterate on code-review findings until clean
---

Fix a GitHub issue end to end: understand it, plan it, implement it test-first, and
work through review feedback — without skipping steps or committing anything
without being asked.

The argument passed to this skill is the issue number or URL. If none is given, ask
for one before proceeding.

This operationalizes the workflow already mandated by this repo's `CLAUDE.md` —
follow that file's wording if the two ever disagree.

## 1. Research & understand — no code yet

- `gh issue view <number> --repo harsha-kadekar/citta --json title,body,labels,comments`
- Read the referenced files and explore the current design (use the Explore agent for
  anything broader than a couple of targeted lookups).
- Identify the acceptance criteria verbatim from the issue body — the plan and the
  final tests must map back to these, not to a paraphrase of them.
- Do not write or edit any code during this step.

## 2. Plan — and stop for confirmation

Write a short plan covering:
- What will change and why, file by file.
- Risks or behavior changes (e.g. "this makes X mandatory, which rejects previously-
  accepted Y").
- The concrete test cases you intend to add, phrased as behaviors, not implementation
  details.

Present the plan and use `AskUserQuestion` to get explicit sign-off before touching
any code. If you believe a case genuinely doesn't need a test, say so and get
explicit confirmation ("I AUTHORIZE SKIPPING TESTS") rather than quietly skipping it.

## 3. Tests first (RED)

- Write failing tests that describe the desired behavior from the plan.
- Run them via the `flutter-test` skill and confirm they fail for the *right* reason
  (missing behavior, not a typo or compile error).
- Do not write the implementation yet.
- **A private root/startup widget you intend to test must become public first.**
  Dart privacy (`_Foo`) is file-scoped, so a widget like `_AppRoot` embedded in
  `main.dart` cannot be imported from a test file. If the plan calls for testing
  it, extract it into its own file under `lib/screens/` (or `lib/widgets/`) as a
  public class before writing the test.
- **Widget tests that touch real storage must run outside the fake-async test
  zone.** Constructing/initializing `AppState` (or anything backed by
  `StorageService`) performs real `dart:io` file I/O; calling it directly inside
  a `testWidgets` body — rather than in `setUp()` or wrapped in
  `tester.runAsync(...)` — hangs the test for its full timeout instead of
  failing fast, because `tester.pump()` never drains real I/O. The same applies
  to fire-and-forget async work a tap triggers (e.g. a dialog's `onPressed`
  calling `appState.mutateConfig(...)` without awaiting it) — wrap the tap
  itself in `runAsync` too, or the underlying write never completes within the
  test. `test/screens/home_screen_test.dart`'s `_makeAndInit` doc comment
  states this rule directly — follow it.
- If a test run doesn't return within a minute or two, don't keep waiting on the
  same foreground call: background it (or give it a short intrinsic
  `testWidgets(..., timeout: const Timeout(Duration(seconds: 20)))`) and add
  `debugPrint` checkpoints between awaits to localize which one is stuck —
  usually the `runAsync` issue above — then remove the scaffolding once green.

## 4. Implement (GREEN)

- Write the minimal code to make the new tests pass.
- Run `flutter-test` again and confirm everything is green, including the existing
  suite — a fix that breaks unrelated tests isn't done.

## 5. Analyze

- Run the `flutter-analyze` skill. Zero issues is the bar — not "just warnings."
- Fix everything it reports before moving on.

## 6. Refactor

- Clean up the implementation (naming, duplication, dead branches) while keeping
  tests green.
- Re-run `flutter-test` and `flutter-analyze` after each meaningful change, not just
  once at the end.

## 7. Code review — run it, don't wait to be asked

Before reporting the issue done, run a dedicated review pass. **Run `/code-review`
and `codex` sequentially, never in parallel or overlapping** — finish 7a completely
(findings fixed, tests/analyze green) before starting 7b. Running them at the same
time has caused real damage: a `/code-review` finder subagent independently invoked
`codex` on its own initiative mid-run, collided with a concurrently-running manual
`codex review`, and the cleanup revert of that subagent's rogue edits clobbered
legitimate fixes already applied to the working tree. Sequencing removes the window
for that collision entirely.

**Review the issue's own code, not whatever is in the current directory.** In a
parallel run each issue has its own worktree, and a review that falls back to the
session's start directory reviews another issue's changes. The shell's directory
can also reset between commands, so a `cd` in an earlier command proves nothing
about the next one. Below, `<worktree>` is the issue's canonical absolute path
(symlinks resolved, for example with `realpath <the worktree path you were
given>` once up front, never from `.`), or the repo root when you aren't using a
worktree.

- **Run every review-related command inside the worktree.** Start each one with
  `cd <worktree> &&`. Before reviewing, run
  `cd <worktree> && realpath . && git rev-parse --show-toplevel` and check that
  it prints the same path twice, and that the path is `<worktree>` (ignoring a
  trailing slash). If not, don't run the review: fix the directory first. This
  is the real guard. The checks below only catch what slips past it.
- **Fetch first:** `cd <worktree> && git fetch origin`, so `origin/master` is
  current and the lists below start from the real branch point.
- **The issue's changed files** are the union of the three lists below, minus any
  stray untracked files that aren't part of the issue (build output, scratch
  files). Those never count as in scope and never go into the commit.

  ```
  cd <worktree> && git diff --name-only origin/master...HEAD   # committed on this branch
  cd <worktree> && git diff --name-only HEAD                   # staged and unstaged
  cd <worktree> && git ls-files --others --exclude-standard    # new, untracked
  ```

  If the list is empty, you are in the wrong tree or have nothing to review, so
  don't review. A non-empty list doesn't prove the target is right, because
  another tree can have changes too. Only the check above proves that.
- **Check findings against the list before acting on them.** A finding can cite
  an unchanged file that the diff breaks (for example, a caller of a changed
  function), and that still counts. In a mixed result, keep the in-scope findings
  and check each remaining one on its own: does it describe something this
  issue's diff causes? If none of the findings are about this issue's changes,
  the review looked at the wrong tree. Discard the whole result, never "fix"
  those files, and note it in your summary. Re-check the target, then re-run
  once. If the second result is also about changes outside the list, don't keep
  re-running: stop and report it to the user, the same way as a reviewer
  disagreement below.
- **A clean result:** the worktree check is what proves a clean result, since a
  review of the wrong, clean tree would also return nothing. As an extra check,
  ask `/code-review` to name the files it reviewed. If it names files but none
  of them are in the list, treat the result as mis-targeted, as above. Extra
  files it read while tracing callers are fine. If it names no files, re-run
  once asking for them; if it still names none, accept the clean result on the
  worktree check and say so in your summary.
  `codex` usually prints only findings, so before running it, confirm the diff it
  will review is non-empty: `cd <worktree> && git diff --stat HEAD` (plus the
  untracked files above) for `--uncommitted`,
  `cd <worktree> && git diff --stat origin/master...HEAD` for `--base`.
- **Guard every review pass against stray edits.** Review tools have left
  edits nobody asked for in issue worktrees (issue #175): a `citta/pubspec.lock`
  re-resolved by the machine's default Flutter instead of the pinned one, and an
  `analyzer: exclude:` block added to `citta/analysis_options.yaml`. Wrap each
  `/code-review` pass (7a) and each `codex` pass (7b) like this. Take the
  snapshot after any amend or commit, right before the review command, and
  make no edits, commits or amends of your own between the two guard commands
  (a moved HEAD makes `check` stop with exit 1). If the review runs in the
  background (a skill call that returns only an agent name), run `check` only
  after its final result or completion notice arrives, never when the call
  returns:

  ```
  cd <worktree> && .claude/skills/fix-github-issue/review-guard.sh snapshot
  # ... run the review, and wait for its final result ...
  cd <worktree> && .claude/skills/fix-github-issue/review-guard.sh check --save-to <dir>
  ```

  `<dir>` is a new directory outside the worktree (for example under your
  session scratchpad); leave `--save-to` out to keep the patches under the
  worktree's git dir. `check` exits 0 when nothing changed. It exits 3 when it
  found stray edits: it has already saved each one (as a patch, or the moved
  file) and put the tree back to the snapshot, so your own edits stay as they
  were. List those files and the save dir in your summary as stray review
  edits, and never commit them. Exit 1 means it could not finish (or that
  HEAD or the branch moved during the review, which it won't undo): look at
  `git status` and the message before going on. The guard doesn't watch
  gitignored files (`build/`, `.dart_tool/`), so if it put back
  `citta/pubspec.lock`, run `../scripts/flutter-pinned.sh pub get` in `citta/`
  again before the next test run.

**7a. `/code-review`** — invoke the `code-review` skill with an explicit target:
the worktree path, `<worktree>`. Say that it should review the diff from the
merge base (`git diff origin/master...HEAD`, plus `git diff HEAD` and untracked
files; not a two-dot `git diff origin/master`, which would include master's newer
commits, and not every file under the path), and name the files it reviewed.
Also tell it not to edit any files, and that if it runs Flutter at all it must
use `../scripts/flutter-pinned.sh` from `citta/`, never a bare `flutter`. Take a
`review-guard.sh snapshot` before invoking it and run `review-guard.sh check`
only once its final result has arrived (see the guard rule above). Never rely on the implicit current directory, and don't pass just the issue's ref instead: a ref target sees only
committed work and misses earlier-round fixes that haven't been amended yet.
Apply the findings check above (keep in-scope findings, discard only when none
relate to this diff), then work through every finding it reports using the
fix/verify process below. Do not start 7b until this is
fully done: findings fixed, regression tests added and verified, full suite +
analyze green.

**7b. `codex`, if available** — check with `command -v codex`. If present, run it
from the worktree root, always in codex's read-only sandbox
(`-c sandbox_mode=read-only`). Without it, codex uses the `workspace-write`
sandbox it gives trusted projects, and its reviewer has run a bare
`flutter test`/`flutter analyze` in the worktree on the machine's default
Flutter, which re-resolved `citta/pubspec.lock` (issue #175). Read-only means
the reviewer can't run tests or analyze; that's fine, since steps 4 and 5 already ran
them on the pinned Flutter. `codex review` takes no custom instructions together
with `--uncommitted` or `--base`, so the sandbox is the only way to stop it
writing. Wrap every codex pass in `review-guard.sh snapshot` and
`review-guard.sh check` (see the guard rule above) as well. `--uncommitted`
reviews every untracked file, so first
move any stray untracked files (build output, scratch files) out of the
worktree, or list them and ask; never delete them without the user's OK. While
the issue's changes are all uncommitted:

```
cd <worktree> && codex review -c sandbox_mode=read-only --uncommitted --title "issue #<N>: <title>"
```

Once the branch has its commit (a later round or a `PR EVENT` fix),
`--uncommitted` sees only the newest edits. That commit exists only because the
user asked for it in step 8 (or the orchestrator's equivalent in a parallel
run), and step 8 folds every later change into it, so amend first. Run each of
these git commands inside the worktree too:

```
cd <worktree> && git add <paths>                # the issue's files, by name
cd <worktree> && git commit --amend --no-edit   # plain --amend opens an editor and hangs a background agent
cd <worktree> && git status --short -- <paths>  # must print nothing
```

Check only the issue's paths, and never `git add -A` to get a clean status. Then:

```
cd <worktree> && codex review -c sandbox_mode=read-only --base origin/master --title "issue #<N>: <title>"
```

`--base` diffs from the merge base with `origin/master` (codex 0.155 runs
`git diff <merge-base>`), so master's newer commits stay out of it. After fixing
codex's findings and writing the review-log entry below, amend again (same three
commands, with `<paths>` now including `docs/codex-review/issue-<N>.md` and any
file created this round). These amends are local. If a PR already exists, push under step 8's
rule (`--force-with-lease`) once the round's fixes are done and before reporting
the round clean. Assume `codex` is already authenticated. Apply the same
findings check to its findings (keep in-scope findings, discard only when none
relate to this diff). Record its findings in this issue's own review file,
`docs/codex-review/issue-<N>.md`. Don't paste the raw CLI transcript. If the file
doesn't exist yet, create it with the heading `# Codex review — issue #<N>`. Then
append an entry: `## Review: issue #<N> — <title>`, then `## Findings`, then
`## Verification`. Put a `---` line between it and any earlier entry in the file.
Only ever write to your own issue's file. One file per issue is what stops
parallel PRs from conflicting on the review log (see
`docs/codex-review/README.md`). If `codex` isn't available, say so and skip 7b;
don't block on it. Work through its findings using the same process, again to completion
before moving on.

Fix/verify process for findings from either source:

1. **Understand the exact failure scenario** the finding describes before touching
   code — don't pattern-match on the summary alone.
2. **Fix it**, and add a regression test that encodes the scenario.
3. **Verify the test actually catches the bug**: temporarily revert just the fix (not
   the test), run the new test and confirm it fails for the reason the finding
   describes, then restore the fix and confirm it passes. Skip this only when the
   fix is a mechanical, obviously-correct change (e.g. deduplication) with no
   behavioral claim to verify.
4. **Run the full suite + analyze** — a fix for one finding must not reintroduce or
   mask another.
5. If a finding's proposed remediation would require a much larger refactor than its
   severity justifies (e.g. touching every call site across the UI for a rare race),
   say so explicitly, do the smallest correct fix, and document the remaining gap
   in your summary rather than silently scoping it down.

**If `/code-review` (7a) and `codex` (7b) disagree on how to fix the same underlying
issue**, do not pick a side yourself — stop and surface the conflict to the user with
`AskUserQuestion`, laying out both proposed fixes and their trade-offs, and proceed
with whichever one they pick.

If asked to "check for new findings" on a later pass, re-read
`docs/codex-review/issue-<N>.md` for content added *since your last pass* (compare
line counts or timestamps). Don't reprocess the whole file. These files are
append-only across rounds. Repeat 7a
then 7b, still sequentially, until a fresh pass of both reports no findings, then
stop; don't go looking for more once the review is clean.

## 8. Do not commit or open a PR unless asked

Report what changed and that tests/analyze/review are clean, then stop. When the
user explicitly asks to commit and/or open a PR:
- Run every git command in steps 8 and 9 inside the worktree, the same way as in
  step 7: `cd <worktree> && git ...`, because the shell's directory can reset
  between commands. Before each amend, stage the issue's files by name
  (`cd <worktree> && git add <paths>`), or the amend changes nothing.
- Create a feature branch — never commit or push directly to `master`. Follow this
  repo's existing convention: `<type>/issue-<N>-<slug>` (see `git branch -a` for
  examples), where `<type>` is a Conventional Commits type (`feat`, `fix`, `refactor`,
  ...).
- Stage only the files relevant to this issue by name — never `git add -A`.
  If the issue changed `citta/pubspec.yaml` (or the Flutter pin), the
  regenerated `citta/pubspec.lock` is one of those files: CI runs
  `flutter pub get --enforce-lockfile` and fails on a stale lock.
- Commit with a Conventional Commits message and the `Co-Authored-By` trailer.
- **One issue, one commit.** The branch holds exactly one commit for the issue.
  Every later change (review fixes, CI fixes, conflict resolution, PR review
  comments) goes into that same commit with
  `cd <worktree> && git commit --amend --no-edit`
  (if the scope changed, rewrite the message and keep the trailer:
  `cd <worktree> && git commit --amend -m "<subject>" -m "<body>" -m "<trailer>"`, where
  `<trailer>` is the commit's existing `Co-Authored-By` line, copied exactly;
  a plain `--amend` opens an editor), and is pushed with
  `cd <worktree> && git push --force-with-lease`.
  Never stack extra commits. If a branch already has several, squash them onto
  the point where the branch left `master`:
  run `cd <worktree> && git merge-base HEAD origin/master`, then
  `cd <worktree> && git reset --soft <that sha>`
  (two commands: `$(...)` triggers a permission prompt), then one commit. Don't
  reset to `origin/master` itself: if `master` has moved on, that would fold a
  reversal of the newer `master` commits into yours. Check with
  `cd <worktree> && git diff <old-head> HEAD` that the tree didn't change, then rebase onto
  `origin/master` if needed. Force-push only this
  issue's branch, always with `--force-with-lease`, never `master`.
- Push and `gh pr create` with a summary and a test plan checklist; return the PR URL.

## 9. Watch PR checks until green

Once a PR exists (from step 8), don't consider the task done at "PR opened" — watch
its checks through to a result:
- `gh pr checks <PR-number-or-URL> --watch` to block until all checks report a final
  status (use the `Monitor` tool or `run_in_background` for this if it runs long;
  don't sit there re-polling manually).
- If any check fails, inspect its log (`gh run view <run-id> --log-failed` or the
  PR's checks output) to find the actual cause, fix it locally, re-run
  `flutter-test`/`flutter-analyze` as appropriate, then stage the fix by name and
  amend the issue's single commit (`cd <worktree> && git add <paths>`, then
  `cd <worktree> && git commit --amend --no-edit`) and push it to the same branch
  with `cd <worktree> && git push --force-with-lease` (see step 8).
- After pushing a fix, go back to watching — repeat until every check is green.
- Only report the PR as done once `gh pr checks` shows all checks passing.
