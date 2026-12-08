# Codex review — issue #116

## Review: issue #116 — Test the F-Droid build locally with fdroidserver

## Findings

- [P1] `fdroid/metadata/com.hkadekar.citta.yml` builds `commit: v0.4.0`, a
  tag that doesn't exist yet (the app is at `0.3.0+4`), so the file can't be
  submitted to fdroiddata as it stands.
  - Not changed in the file: no existing tag is buildable (`v0.1.0` to
    `v0.3.0` pin no Flutter in `citta/mise.toml` and have no committed
    `citta/pubspec.lock`), so the entry has to name the first release that
    has both, which isn't cut yet. The entry was already documented as a
    placeholder. `docs/fdroid-build.md` now says so plainly and makes cutting
    that release, pointing the entry at it and running
    `scripts/fdroid-local-build.sh --ref vX.Y.Z` the step before the
    fdroiddata merge request.

## Verification

- Ran after five `/code-review` passes on the change. Those led to:
  - The script tests the recipe committed at `--ref`, not the working tree,
    and points only the newest enabled build entry at the ref (an entry with
    `disable:` is skipped, as `fdroid build -l` does). The #110 recipe tests
    read that same entry.
  - The script refuses a work dir inside the repository (or the main
    checkout, from a linked worktree), a ref on no local branch or tag, and
    a ref with no `citta/pubspec.yaml`. It removes an earlier run's APK
    before building, so a skipped build can't pass for a new one.
  - The checkout path is written to `Repo:` YAML-quoted and passed to awk
    through `ENVIRON`, so `" #"`, `": "` and backslashes survive.
  - Gradle runs on `citta/mise.toml`'s Java (17); the host's JDK 25 fails
    Gradle 8.14. The throwaway key for `--install` is kept in the work dir
    and reused; `adb`/`keytool` are checked before the build.
  - Each fix has a regression test, checked to fail with the fix reverted.
    The script's whole flow is tested offline against a fake `fdroid`,
    fdroiddata and SDK.
- A real `fdroid build` (fdroidserver 2.4.6) of the committed recipe
  succeeded; the result is in `docs/fdroid-build.md`.
- `flutter test` and `flutter analyze` pass.

---

## Review: issue #116 — Test the F-Droid build locally with fdroidserver (round 2)

## Findings

- None. Codex (`codex review --base origin/master`) found the metadata, the
  local-build script and its tests consistent, and the placeholder `v0.4.0`
  entry documented as a pre-submission step.

## Verification

- Ran after a sixth `/code-review` pass with no correctness findings (its
  one documentation nit, stale "above/below" and `.gitignore` references in
  `docs/fdroid-build.md` and `citta/mise.toml`, was fixed).
- `flutter test` and `flutter analyze` pass.
