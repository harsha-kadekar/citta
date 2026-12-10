# Codex review — issue #124

## Review: issue #124 — Meet Google Play target API level requirement

## Findings

None. `codex review --uncommitted` reported that the SDK values are pinned
consistently at the API level Flutter 3.44.5 already provided (36), and that
`citta/test/platform/target_sdk_test.dart` checks the intended Gradle and
manifest invariants.

Earlier `/code-review` rounds (fixed before this pass):

- `docs/RELEASING.md`: the targetSdk check now says to bump in its own PR,
  following `docs/android-target-sdk.md`, rather than in the release's
  version-bump commit (which may change only three files).
- `docs/android-target-sdk.md`: notes that `minSdk` and `ndkVersion` still
  follow Flutter, and why; the bump steps now include updating the
  build.gradle.kts comment; the table says "no local-network access", not
  "no network use", since plugins declare `ACCESS_NETWORK_STATE`.
- `target_sdk_test.dart`: the comment/string stripper's doc names the
  nested-template-string limitation.
- Declined: a date-based test that fails after the next August 31 (it would
  turn CI red on unrelated PRs; the release checklist covers it), and a full
  Kotlin lexer for the test (same accepted approach as
  `dependency_info_test.dart`).

## Verification

- `flutter test`: all 1397 tests pass (2 skipped), including the 4 new
  tests in `target_sdk_test.dart`, which failed before the pin (targetSdk and
  compileSdk came from `flutter.*`).
- `flutter analyze`: no issues.
- A debug APK built with the pinned toolchain reports
  `compileSdkVersion='36'` and `targetSdkVersion:'36'` (`aapt2 dump badging`).
