# Codex review — issue #214

## Review: issue #214 — Build one APK per ABI for F-Droid (/code-review round 1)

## Findings

1. **A universal build or app bundle got a lower versionCode than the split
   APKs** (`citta/android/app/build.gradle.kts`). The override touched only
   outputs with an ABI filter, so a universal APK or a Google Play bundle
   kept versionCode `N` (7 for `+7`), below every split APK (61 and up). A
   phone with F-Droid's build could then never update from Play. Fixed:
   `defaultConfig` sets `versionCode = flutter.versionCode * 10` and the
   split override adds only the ABI digit (`variant.versionCode +
   abiVersionCode`). The split codes are unchanged (61/62/63 for `+6`); a
   universal build or bundle gets `N * 10` (60), above every earlier
   release's APKs. RELEASING.md describes the one case left: a phone with
   the same release's split APK gets Play's build from the next release on.
2. **`--abi` could fall back to an older version's build entry**
   (`scripts/fdroid-repro-build.sh`, and `emit_metadata` in
   `scripts/fdroid-local-build.sh`). Both searched every enabled entry for
   the ABI, so if the newest version had no entry for it, an older
   version's recipe was built against the ref, and CI could publish an APK
   F-Droid would never build. Fixed: both search only the newest version's
   entries and fail (exit 2) when that version has none for the ABI.

## Verification

- Regression tests: `a universal build or app bundle outranks every earlier
  release` and the updated Gradle check (fdroid_metadata_test.dart), and
  `never falls back to an older version's entry for the ABI` for both
  scripts (fdroid_metadata_test.dart, reproducible_build_test.dart). With
  each fix taken out, all four failed (the scripts exited 0 instead of 2;
  Gradle kept `flutter.versionCode`); with the fixes back they pass.
- Real builds with the fixed Gradle file at `0.4.0+5`: `flutter build apk
  --release --split-per-abi --target-platform=android-arm64` gives
  versionCode 52 and a universal `flutter build apk --release` gives 50
  (`aapt2 dump badging`). Before the fix, the three split APKs were 51, 52
  and 53, so the split codes are unchanged.

---

## Review: issue #214 — Build one APK per ABI for F-Droid (/code-review round 2)

## Findings

1. **F-Droid could show no "What's new" for a release**
   (`citta/test/platform/fastlane_metadata_test.dart`). F-Droid reads
   `changelogs/<versionCode>.txt`, and each APK's versionCode is now
   `N * 10 + 1/2/3`, but the test required only `<N>.txt`, so a release
   that added only that file passed. Fixed: a new test requires
   `changelogs/<N*10+d>.txt` for each ABI's digit, with the same text as
   `<N>.txt`. `51.txt`, `52.txt` and `53.txt` (copies of `5.txt`, for the
   current `0.4.0+5`) are added so it passes now, and RELEASING.md's
   checklist says the test enforces all four files.

## Verification

- `has the same changelog for each ABI's versionCode` failed before the
  copies existed (`changelogs/51.txt is missing`) and passes with them.

---

## Review: issue #214 — Build one APK per ABI for F-Droid (/code-review round 3)

## Findings

1. **Google Play's "What's new" would come from the wrong file**
   (`docs/RELEASING.md`, `citta/test/platform/fastlane_metadata_test.dart`).
   After round 1 an app bundle has versionCode `N * 10`, and fastlane
   `supply` reads `changelogs/<versionCode>.txt`, but the checklist and the
   test still made `<N>.txt` the base. Plain `<N>.txt` names could also
   collide with the per-ABI copies later (`+51` against `+5`'s `51.txt`).
   Fixed: the release changelog is `<N*10>.txt` and the per-ABI copies must
   match it; `50.txt` is added for the current `+5`, and the checklist says
   so. `4.txt` and `5.txt` stay as the changelogs of the releases before #214.
2. **A dry run of a ref from before #214 failed with a confusing error**
   (`.github/workflows/release-pipeline.yml`). The workflow comes from the
   branch, the scripts from the ref, and an older `fdroid-repro-build.sh`
   has no `--abi`. Fixed: each leg first checks that the ref's recipe has an
   entry for its ABI and stops with "has no <abi> build entry ... this
   pipeline builds refs from issue #214 on". RELEASING.md's dry-run section
   says so. Building old refs per ABI isn't possible (their Gradle has no
   per-ABI codes), and tags are never rebuilt for release.

## Verification

- `has a changelog for the current versionCode, N * 10` and `has the same
  changelog for each ABI's versionCode` failed before `50.txt` existed
  (`changelogs/50.txt is missing`) and pass with it.
- `refuses a ref whose recipe has no entry for the leg's ABI` failed before
  the step existed and passes with it. It runs the step's own script
  against a recipe with the leg's ABI (passes), another ABI's only (fails)
  and a universal entry (fails, naming #214).

---

## Review: issue #214 — Build one APK per ABI for F-Droid (/code-review round 4, codex round 1)

## Findings

- `/code-review` round 4: no findings.
- codex round 1, **[P1] the recipe names `v0.4.1`, which doesn't exist yet,
  and drops the `v0.4.0` entry** (`fdroid/metadata/com.hkadekar.citta.yml`).
  Not changed: this file is the copy of the fdroiddata merge request's
  metadata, which after this issue carries only the three split entries of
  the first per-ABI release (the reviewer asked for the split, so a
  universal `v0.4.0` entry would not be accepted). Its `versionName`,
  `versionCode` and `commit` are placeholders for that release, as
  docs/fdroid-build.md says (the same was true of `v0.4.0` before it was
  tagged). The v0.4.1 release PR comes right after this one and creates the
  tag before the merge request is updated. The CI and local builds don't
  read `commit:`.
- codex left two stray edits (issue #175), which review-guard put back:
  `citta/analysis_options.yaml` and `citta/pubspec.lock` (patches under the
  session scratchpad, `guard-214-e/`). Not committed; `pub get` was run
  again on the pinned Flutter.

## Verification

- No code change from this round.

---

## Review: issue #214 — Build one APK per ABI for F-Droid (branch dry run 1)

## Findings

1. **Two of the three legs had no Gradle wrapper**
   (`.github/workflows/release-pipeline.yml`). `citta/android/gradlew` is
   generated by a Flutter build and gitignored, and the only build before the
   classpath step (`./gradlew ... releaseRuntimeClasspath`) was the debug
   build, which now runs in the arm64-v8a leg only. The branch dry run
   (run 52014019507) failed in the x86_64 leg with `./gradlew: No such file
   or directory`, and fail-fast cancelled the others. Fixed: every leg runs
   `flutter build apk --config-only` (about 1.5 s, no compile) before it.

## Verification

- `every leg generates the Gradle wrapper before using it` failed before the
  step existed and passes with it.
- Locally, in a fresh worktree of the branch with no `android/gradlew`,
  `flutter build apk --config-only` created it and the classpath command
  then ran.

---

## Review: issue #214 — Build one APK per ABI for F-Droid (/code-review round 5)

## Findings

1. **The classpath step's `> ../build/release-runtime-classpath.txt` might
   fail in the legs without the debug build**, if nothing creates
   `citta/build/` there. Not changed: disproved by the second branch dry run
   (run 52015410419), whose armeabi-v7a leg (debug build skipped) ran "List
   release runtime classpath" and "Check for non-free dependencies"
   successfully after "Generate the Gradle wrapper".

## Verification

- Step results of run 52015410419, armeabi-v7a leg: Generate the Gradle
  wrapper ✓, Build debug APK skipped, List release runtime classpath ✓,
  Check for non-free dependencies ✓.

---

## Review: issue #214 — Build one APK per ABI for F-Droid (branch dry run 2)

## Findings

1. **The privacy check found no merged release manifest in a split build**
   (`citta/test/platform/privacy_policy_test.dart`). Run 52015410419's
   armeabi-v7a leg failed "merged release manifest does not request the
   INTERNET permission" with `PathNotFoundException` for
   `.../merged_manifests/release/processReleaseManifest/AndroidManifest.xml`:
   with `--split-per-abi`, AGP writes one merged manifest per ABI, under
   `processReleaseManifest/<abi>/AndroidManifest.xml` (seen in a clean local
   split build). Fixed: `mergedReleaseManifests` finds the universal file
   and every ABI's, the test requires at least one and checks each for
   INTERNET, and it skips (or fails, with CITTA_REQUIRE_RELEASE_MANIFEST=1)
   only when there is none.

## Verification

- New tests for `mergedReleaseManifests` (universal layout, split layout
  with two ABIs, no build) failed to compile before the function existed and
  pass now.
- After a clean local `flutter build apk --release --split-per-abi
  --target-platform=android-arm`, the merged-manifest test runs (not
  skipped) against `processReleaseManifest/armeabi-v7a/AndroidManifest.xml`
  and passes, also with CITTA_REQUIRE_RELEASE_MANIFEST=1.

