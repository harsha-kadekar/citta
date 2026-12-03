---
name: citta-ship
description: Review, commit, and push all changes in the Citta project to GitHub
---

Review, commit, and push all changes in the Citta project to GitHub.

Follow these steps carefully:

## 1. Check current state
Run `git status` to see modified and untracked files.

## 2. Review untracked files
For each untracked file, decide:
- **Commit**: source code, assets, tests, config files, documentation
- **Ignore**: build artifacts, generated files, IDE/editor files, local secrets

Common files to ALWAYS ignore (add to `citta/.gitignore` if not already there):
- `/build/`, `.dart_tool/`, `.flutter-plugins`, `.flutter-plugins-dependencies`
- `.idea/`, `*.iml`, `.vscode/`
- Platform dirs: `/ios/`, `/linux/`, `/macos/`, `/windows/`, `/web/` (note: `/android/` is tracked in this project)

Always commit `citta/pubspec.lock` (never ignore it): F-Droid's scanner requires it, and the
non-free dependency check reads it (issue #109, docs/fdroid-dependency-audit.md).

The `.claude/` directory is already handled by the user's global gitignore — do not touch it.

## 3. Update .gitignore if needed
If any untracked files should be ignored, add them to `citta/.gitignore` before staging.

## 4. Run code review
Invoke `/code-review` and work through every finding before proceeding:
- For each CONFIRMED or PLAUSIBLE finding, apply the fix.
- Re-run the `flutter-analyze` and `flutter-test` skills after fixes to confirm nothing broke.
  They use the pinned Flutter (`scripts/flutter-pinned.sh`); another Flutter would rewrite
  the committed `pubspec.lock` and CI's `--enforce-lockfile` would reject it.
- Only move on when the review returns no actionable findings.

## 5. Run Codex review
Ask the user to run the Codex review:
> "Please run the Codex review now (e.g. via your Codex CLI or UI) and let me know when it's done."

Wait for the user to confirm completion, then read the newest entry in this change's
review file, `docs/codex-review/issue-<N>.md`, where `<N>` is the issue being
shipped. If the change isn't tied to an issue, or you can't tell which file the
review went into, ask the user.
- If it reports findings, apply fixes and re-run the `flutter-analyze` and `flutter-test` skills (pinned Flutter, as in step 4).
- Repeat until the newest entry in that file reports no findings.
- Only move on when the file confirms a clean review.

## 6. Stage appropriate files
Use `git add` with specific file paths — never `git add -A` or `git add .`.

## 7. Commit
- Use the Conventional Commits format: https://www.conventionalcommits.org/en/v1.0.0/
- Format: `<type>(<scope>): <description>` where type is one of:
  `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `ci`, `style`, `perf`
- Example: `feat(audio): pre-initialize player on app start`
- Always append the `Co-Authored-By` trailer for the current model.
- If the change is for a GitHub issue, the branch holds **exactly one commit**.
  If the branch already has that issue's commit, `git commit --amend` it instead
  of adding another, and push with `git push --force-with-lease` (never to
  `master`).

## 8. Create a pull request
Push the branch to remote and open a PR — never push directly to master:
```
git push origin <branch-name>
gh pr create --title "<title>" --body "<body>"
```
Return the PR URL so the user can review and merge it.
