# Codex review — issue #222

## Review: issue #222 — Plain exports and imported files stay readable in the cache with encryption on

## Findings

**Round 1, `/code-review`: the startup sweep could delete a share target's file (important, fixed).**
Android can kill Citta while the share target (Drive, a mail draft) still holds
a content URI to share_plus's copy in `<cache>/share_plus/`. A cold start would
then sweep that copy away. Fix: `sweepExportCacheFiles` keeps share_plus copies
younger than `StorageService.sharedCopyMinAge` (1 hour).

**Round 2, `/code-review`: the unawaited startup sweep could race an export or import (important, fixed).**
A user who taps Export or Import while the sweep is still running could lose
the file mid-flight. Two fixes:
- The sweep now keeps any file modified less than 2 s before it started, or
  later.
- It removes a `file_picker/<millis>/` folder only if it emptied that folder
  itself. file_picker makes the folder before it copies the file in.

**Round 3, `/code-review`:** no findings.

**Round 1, `codex review --uncommitted`:** no actionable findings.

**Known gap (accepted by the user):** share_plus's copy of the last shared
export stays readable in `<cache>/share_plus/` until the next share, which
share_plus clears itself, or the next app start more than an hour after the
share. It is not deleted when the user returns to the app, because the share
target may still be reading it.

## Verification

- Each fix has a regression test in `citta/test/services/storage_service_test.dart`:
  - a young share_plus copy is kept;
  - an export or picked file written while the sweep runs is kept;
  - an empty picker folder the sweep didn't empty is kept.
- Each of those tests failed with its fix temporarily reverted, and passed with
  the fix back in.
- Full `flutter test` suite passes (1760 tests). `flutter analyze` reports no
  issues. Both were run with `scripts/flutter-pinned.sh`.
- `review-guard.sh` found no stray edits after any review pass.

---

## Review: issue #222 — rebase onto master with #220/#224 (PR #234 conflict)

## Findings

**Rebase:** `AppBootstrapper.run` conflicted with #220's custom-audio move.
Both are kept. The move runs first, then the unawaited cache sweep starts. The
sweep only deletes JSON files, so a custom bell still under `cache/file_picker/`
is never touched.

**`/code-review`: an export started during the startup sweep could fail (important, fixed).**
The export reuses the per-day name `citta_export_<date>.json`. If a stale
file with that name is in the cache, the sweep can read its old timestamp,
the new export can overwrite it, and the sweep then deletes the new file
before share_plus copies it. Fix: `StorageService.waitForCacheSweep()`
returns the running sweep's future, and `DataSection._exportData` awaits it
before `writeExportFile`. `writeExportFile` is unchanged.

## Verification

- New tests in `storage_service_test.dart`:
  - `waitForCacheSweep` completes only after a running sweep is done (it
    failed against a stub that returned at once);
  - `waitForCacheSweep` completes when no sweep ran.
- Full suite passes (1823 tests). `flutter analyze` is clean (pinned Flutter).

**`codex review --base origin/master`** (after the fix above was amended in):
no actionable findings. review-guard found no stray edits after either pass.
