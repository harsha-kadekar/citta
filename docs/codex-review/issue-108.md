# Codex review — issue #108

## Review: issue #108 — Disable Google dependency-info blob in APK/AAB

## Findings

- `/code-review` (7a, medium) against the worktree diff found 3 nits, all in
  `citta/test/platform/dependency_info_test.dart`. All are fixed:
  1. The "inside `android { }`" test only checked that the block came after the
     `android {` header, so a block moved into the trailing `flutter { }` still
     passed. The test now cuts out the `android { }` span (header to first
     column-0 `}`), looks for the block only there, and requires exactly one
     `dependenciesInfo` in the file.
  2. The regexes depended on exact whitespace, and the "never turned back on"
     check only caught `= true`. They now allow flexible whitespace, and each
     flag must appear exactly once in the file, as `= false`. That rejects
     `= true`, `.set(true)` and a second assignment elsewhere.
  3. The file wasn't `dart format`ted. Now it is.
- `codex review --uncommitted --title "issue #108: Disable Google dependency-info blob in APK/AAB"`
  reported no findings: "The Gradle configuration correctly disables dependency
  metadata in both APKs and bundles, and the added test verifies the intended
  placement and values." It also checked from the AGP 8.11.1 jar that the
  `DependenciesInfo` defaults are `true`, so the explicit `false` values are
  needed.

## Verification

- RED: all 4 new tests failed before the gradle change, because the block was
  missing.
- Regression check for findings 1–2: moving the block into `flutter { }` failed
  3 tests, and changing it to `includeInApk.set(true)` failed 2. Both were
  restored afterwards.
- `flutter test` (Flutter 3.44.5): 1020 tests passed. `flutter analyze`: no
  issues.
- Acceptance criterion, checked with a script that lists the APK Signing Block
  pair IDs, on a release APK signed with a throwaway key (deleted afterwards):
  - before: `0x7109871a 0x504b4453 0x42726577`, so DEPENDENCY_INFO_BLOCK is
    present
  - after: `0x7109871a 0x42726577`, so it is absent. The v2 signature and the
    verity padding remain, and `apksigner verify` passes.
- AAB: `BUNDLE-METADATA/com.android.tools.build.libraries/dependencies.pb` was
  present before and is absent after, in both signed and
  `CITTA_ALLOW_UNSIGNED=1` builds.
- `CITTA_ALLOW_UNSIGNED=1 flutter build apk --release` still builds an unsigned
  APK with no signing block.

---

## Follow-up: round 2

## Findings

- `/code-review` (7a, medium, round 2) found 2 nits, both fixed. The test was
  matching raw text with comments left in, which caused two problems:
  1. A commented-out `dependenciesInfo` block still passed all 4 tests, even
     though the blob would be back in the APK.
  2. A harmless comment that named a flag broke the "exactly once" checks.

  The test now strips `/* */` and `//` comments before it slices out or
  matches anything. (The script has no `//` inside string literals.)
- `codex review --uncommitted` (7b, round 2) reported no findings: "The Gradle
  configuration correctly disables dependency metadata for both APKs and AABs,
  and the added regression test passes."

## Verification

- With the block commented out, all 4 tests fail. A comment that names
  `includeInApk` no longer breaks the test.
- `flutter test`: 1020 tests passed. `flutter analyze`: no issues.

---

## Follow-up: round 3

## Findings

- `/code-review` (7a, medium, round 3) found 4 nits:
  1. The round-2 entry had no `## Verification` section. Fixed: it is added
     above.
  2. The comment stripper could cut a `//` inside a string literal, such as a
     URL. Fixed: string literals are now matched first and blanked to `""`,
     so neither `//` nor braces inside them affect parsing.
  3. The end of `android { }` was taken as the first column-0 `}`. Fixed: the
     span now runs to the matching closing brace, found by counting braces
     after comments and strings are stripped.
  4. The test reads its file relative to `citta/`, so it fails when run from
     another directory. Not changed: every existing `test/platform/` test
     does the same, and `flutter test` always runs from the package root.

## Verification

- Mutation checks on `build.gradle.kts`, each restored afterwards:
  - commented-out block: fails (4)
  - `includeInApk.set(true)`: fails (2)
  - block moved into `flutter { }`: fails (3)
  - comment naming the flag: passes
  - `val u = "https://x/{ } // y"` inside `android { }`: passes
  - nested block whose `}` sits at column 0: passes
- `flutter test`: 1020 tests passed. `flutter analyze`: no issues.
- `codex review --uncommitted` (7b, round 3) reported no findings: "The
  Android Gradle configuration correctly disables dependency metadata in both
  APKs and bundles, and the added regression test verifies the intended
  placement and values."

---

## Follow-up: round 4

## Findings

- `/code-review` (7a, medium, round 4) found 7 nits, none in the Gradle change:
  1. The `dependenciesInfo` body was captured with `[^}]*`, so a nested block
     cut it short. Fixed: it now uses the same brace matching as
     `android { }`.
  2. Only the app script was guarded. Fixed: a new test checks that neither
     `android/build.gradle.kts` nor `android/settings.gradle.kts` mentions
     `dependenciesInfo`, `includeInApk` or `includeInBundle`.
  3. The header comment said "signed with" a Google key. Fixed: it now says
     "encrypted with".
  4. The APK and bundle tests failed with no explanation when the block was
     missing. Fixed: both now give a reason.
  5. Nested block comments, raw `"""` strings and char literals aren't
     handled by the stripper (3 findings). Not fixed: a full Kotlin lexer is
     out of proportion for a guard test, and none of these constructs appear
     in the scripts. The limitation is documented on
     `_stripCommentsAndStrings`.

## Verification

- Mutation checks, each restored afterwards:
  - commented-out block: fails
  - `.set(true)`: fails
  - block moved into `flutter { }`: fails
  - `dependenciesInfo.includeInApk = true` added to the root
    `android/build.gradle.kts`: fails
  - comment naming the flag: passes
  - URL string with braces: passes
  - column-0 nested `}`: passes
  - nested `if (true) { }` inside `dependenciesInfo`: passes
- `flutter test`: 1021 tests passed. `flutter analyze`: no issues.
- `codex review --uncommitted` (7b, round 4) reported no findings: "The Gradle
  configuration correctly disables dependency metadata in both APKs and
  bundles, and the added regression test validates the intended placement and
  values."

---

## Follow-up: round 5

## Findings

- `/code-review` (7a, low, round 5) reported no findings.
- codex round 4 (above) was clean, so both reviews are now clean.

## Verification

- No changes since round 4. `flutter test` passes 1021 tests and
  `flutter analyze` reports no issues.
