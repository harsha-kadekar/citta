# Codex review — issue #111

## Review: issue #111 — Make release builds reproducible (F-Droid developer-signed APK)

## Findings

- None. `codex review --uncommitted` found the reproducible-build workflow,
  metadata, script and tests consistent, and its focused platform test run
  passed. It left no edits in the working tree.

## Verification

- Codex ran after five `/code-review` passes on the change, which led to these fixes:
  - The script unsets the caller's `ANDROID_NDK*`/`NDK`, `PUB_CACHE`,
    `FLUTTER_ROOT` and `CITTA_ALLOW_UNSIGNED` variables. At F-Droid's
    build root it refuses any `ANDROID_HOME` other than `/opt/android-sdk`.
    It refuses a build root holding shell metacharacters, since the recipe
    uses `$$flutter$$` unquoted. A reused Flutter srclib is pointed at
    `CITTA_FLUTTER_GIT`, then reset and cleaned.
  - The release job:
    - kills the Gradle and Kotlin daemons before each build;
    - removes the Flutter srclib and the keystore before the unsigned
      rebuild, and removes all key material in an `if: always()` step;
    - requires `/opt/android-sdk` to be absent or a symlink to
      `$ANDROID_HOME`;
    - checks with `readelf` that the unstripped native libraries name the
      `/opt/android-sdk` NDK, not the runner's real path;
    - fails, rather than skips, the privacy-manifest check when the merged
      manifest is missing (`CITTA_REQUIRE_RELEASE_MANIFEST`).
  - `scripts/fdroid-local-build.sh` leaves `Binaries` out of its local
    metadata, because `fdroid build` would otherwise download the release APK
    and fail the comparison.
  - The docs now cover what the script doesn't emulate (the source scan and
    the `signingConfigs` removal), that the fdroiddata recipe must stay
    identical to this repo's, and what happens on F-Droid to a tag whose
    comparison fails.
  - Each behavior fix has a regression test, checked to fail without the fix.
  - One finding was not acted on: that `v0.4.0` was already released the old
    way. No `v0.4.0` tag exists (the latest is `v0.3.0`), and
    `docs/fdroid-build.md` requires the first F-Droid tag to be cut after
    #111 is merged.
- Real builds:
  - Two clean builds of one commit at the same paths were byte-identical.
  - Builds at different app paths, or with a different `ANDROID_HOME`,
    differed only in `libapp.so` (which holds the build path) and
    `libdartjni.so` (its GNU build ID).
  - A symlinked SDK path gave the same APK as a real directory at that path.
  - Two runs of `scripts/fdroid-repro-build.sh` on `HEAD` gave identical APKs.
- `flutter test` (1393 passed, 2 skipped) and `flutter analyze` pass.
- Not verified: signed versus unsigned with `apksigcopier compare`. The user
  chose to rely on the release job's check, so the first release tag is its
  first real run. A match with F-Droid's own build server is also unverified,
  because its JDK and NDK path differ from CI's.
