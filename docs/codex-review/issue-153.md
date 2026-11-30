# Codex review — issue #153

## Review: issue #153 — Pin Flutter locally to match CI

## Findings

- None. Codex (`codex review --uncommitted`) found the `citta/mise.toml` pin,
  `scripts/flutter-pinned.sh`, the three Flutter skills and the sync test
  consistent with CI's `flutter-version: 3.44.5`.

## Verification

- This ran after the first `/code-review` pass had been applied. That pass led
  to:
  - The wrapper and the test only read the pin from the `[tools]` table, and
    accept mise's `-stable` suffix.
  - The skills' note on Flutter rewriting `analysis_options.yaml` /
    `gradle.properties` only reverts files that had no uncommitted edits.
  - The README Setup and Test commands go through the wrapper.
  - The failure-path tests check text that only their own error message
    contains.
- Each new regression test was seen failing with its fix reverted and passing
  with it restored.
- `flutter test` (3.44.5, through the wrapper): all tests pass.
  `flutter analyze`: no issues.

---

## Review: issue #153 — follow-up after second `/code-review` pass

## Findings

- [P2] The CI check counted `flutter-version` inputs and
  `subosito/flutter-action` steps across the whole workflow. A
  `flutter-version` on another action could stand in for an unpinned Flutter
  step. Fixed: `ciFlutterActionVersions` reads each version from its own
  flutter-action step and reports a step with none as `null`.

## Verification

- The second `/code-review` pass, applied before this run, led to:
  - The wrapper resolves the binary once (`mise which flutter` from
    `citta/`), checks that binary's version, and runs it from the caller's
    directory, so relative path arguments work.
  - A missing SDK fails fast and is not downloaded silently.
- New tests: "reports a flutter-action step with no version as unpinned", and
  the real-`ci.yml` check. The real-`ci.yml` check was seen failing (`[null]`)
  with one `flutter-version` removed from `ci.yml`. It passes with the file
  restored.
- Full suite and analyze green.

---

## Review: issue #153 — follow-up after third and fourth `/code-review` passes

## Findings

- None (two runs).

## Verification

- The `/code-review` passes applied before these runs led to:
  - Only `mise which`'s stdout is used as the path, so mise warnings on stderr
    no longer break it.
  - CI steps are split by the indentation of the step's `- `, so nested lists
    and `run: |` scripts stay with their step, and comment lines are skipped.
  - The script unsets `CDPATH`.
  - Flutter's own stderr is shown when the version check fails.
  - The test finds `bash` portably and skips the wrapper tests without it.
- Each new regression test was seen failing with its fix reverted.
- Full suite and analyze green.

---

## Review: issue #153 — follow-up after fifth through seventh `/code-review` passes

## Findings

- None after the fifth and sixth passes.
- After the seventh pass:
  - [P2] The wrapper needs bash, so PowerShell/cmd users on Windows had no
    documented way to run the pinned Flutter. Fixed in the README: use Git
    Bash/WSL, or `mise exec -- flutter <args>` from `citta/`, which uses the
    same pin without the version check.
  - [P2] `.claude/settings.json` allowlists only bare `flutter test`/`analyze`
    and the absolute 3.44.5 binary, not `scripts/flutter-pinned.sh`, so the
    skills' runs will ask for permission. Not changed here, because it is a
    permission-settings change that needs the user's approval. Listed as a
    known gap in the PR.

## Verification

- The `/code-review` passes applied before these runs led to:
  - The wrapper applies the rest of `citta/mise.toml`'s environment
    (`mise env`, so `java = "17"` reaches Gradle).
  - It fails if the pinned Java is missing, and checks the `eval`.
  - It trims `[ tools ]` headers.
  - The sync test covers every workflow file under `.github/workflows/` and
    quoted `uses:` values.
  - The skills no longer pass `JAVA_HOME` themselves.
- Each new regression test was seen failing with its fix reverted.
- `flutter build apk --debug` through the wrapper builds. Flutter's
  `gradle.properties` rewrite was reverted.
- Full suite (1047 tests) and analyze green on Flutter 3.44.5.
