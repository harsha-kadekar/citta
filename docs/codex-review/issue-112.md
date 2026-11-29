# Codex review — issue #112

## Review: issue #112 — Allow unsigned release builds so F-Droid's build server succeeds

## Findings

- **[P2] "Remove the unsupported Flutter `-P` invocation"**
  (`docs/android-signing-key.md`). Codex claimed that
  `flutter build apk --release -PallowUnsignedRelease=true` fails because
  Flutter's argument parser rejects `-P`. **Rejected as incorrect.**
  - Both the CI-pinned Flutter 3.44.5 and the local 3.50.1 define
    `-P` / `--android-project-arg` on build commands.
    - In 3.44.5 it is `flutter_command.dart`, `addMultiOption(kAndroidProjectArgs, abbr: 'P')`.
    - In 3.50.1 it is `runner/options/common_options.dart`. It is listed under
      `flutter build apk --help -v` and hidden from the non-verbose help, which
      is probably why it looked unsupported.
  - Checked with a real build: with Flutter 3.44.5,
    `CITTA_ALLOW_UNSIGNED` unset and no `key.properties`,
    `flutter build apk --release -PallowUnsignedRelease=true` succeeded
    ("Built build/app/outputs/flutter-apk/app-release.apk"). Without the flag
    the same build fails with the guard. So Flutter does pass `-P` through to
    Gradle.
  - The doc keeps the `-P` form. It still recommends `CITTA_ALLOW_UNSIGNED=1`
    for the F-Droid recipe.

No other findings.

## Verification

- `codex review --uncommitted` run from the issue worktree against the full
  diff (`citta/android/app/build.gradle.kts`, `docs/android-signing-key.md`,
  `citta/test/platform/unsigned_release_test.dart`).
- Checked the finding against the Flutter 3.44.5 and 3.50.1 `flutter_tools`
  sources and with a real release build (above).
- `flutter test` (3.44.5): 922 passed. `flutter analyze` (3.44.5): no issues.

---

## Follow-up review: issue #112 — rounds 2 and 3

## Findings

No findings. Round 2 ran after the round-1 `/code-review` fixes (bare
`-PallowUnsignedRelease` flag, unsigned-APK and `gradle.properties` warnings
in the doc, tighter static tests). Round 3 ran after the later `/code-review`
fixes (`isEmpty()` instead of `isBlank()`, the unsigned AAB warning). Both
passes reported that the bypass is opt-in, accepts only explicit values and
keeps the default signing guard.

## Verification

- `codex review --uncommitted` run from the issue worktree, twice.
- With Flutter 3.44.5, no `key.properties`, and the bypass forms below:
  - Built: `CITTA_ALLOW_UNSIGNED=1`, `-PallowUnsignedRelease` (bare),
    `-PallowUnsignedRelease=true`, `ORG_GRADLE_PROJECT_allowUnsignedRelease=true`.
    `apksigner verify` reports the APK as unsigned.
  - Failed with the guard: no bypass, `CITTA_ALLOW_UNSIGNED=0`,
    `-PallowUnsignedRelease=false`, `=0` and `= `.
- `flutter test`: 922 passed. `flutter analyze`: no issues.
