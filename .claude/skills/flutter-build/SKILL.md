---
name: flutter-build
description: Build the Citta Flutter app as a release APK
---

Build the Citta Flutter app as a release APK.

## Setup: resolve paths first

1. **Flutter**: always run Flutter through `<repo-root>/scripts/flutter-pinned.sh`,
   where `<repo-root>` is the output of `git rev-parse --show-toplevel` (this works
   in worktrees too). It runs the version pinned in `citta/mise.toml` (the one CI
   uses) through mise, and exits with an error if mise resolves any other version.
   Never fall back to another `flutter` (whatever is on PATH, a global mise version,
   `$HOME/flutter/...`): if the script fails, stop and report its error. The usual
   fix is `mise install` (and `mise trust` if asked) from `citta/`.
2. **Java**: nothing to resolve. The script applies `citta/mise.toml`'s
   environment (`java = "17"`, including `JAVA_HOME`) through `mise env`, so
   don't pass `JAVA_HOME` yourself; it would be replaced.
3. **Android SDK**: use `$ANDROID_HOME` if set, otherwise default to `$HOME/Android/Sdk`

## Run build

From the `citta/` subdirectory of `<repo-root>`, first get dependencies then build:

```
ANDROID_HOME=<resolved-android-sdk> \
ANDROID_SDK_ROOT=<resolved-android-sdk> \
<repo-root>/scripts/flutter-pinned.sh pub get

ANDROID_HOME=<resolved-android-sdk> \
ANDROID_SDK_ROOT=<resolved-android-sdk> \
<repo-root>/scripts/flutter-pinned.sh build apk --release
```

## Report results
- If successful, report the APK location and file size
- If it fails, show the full error output
- Flutter sometimes rewrites `citta/analysis_options.yaml` or `citta/android/gradle.properties` on its own. Note `git status` for those two files before the run. If the run changed one that had no uncommitted changes before, revert it with `git checkout -- <file>` and say so. If it already had your own edits, show the diff and undo only the lines Flutter changed. Never commit Flutter's rewrites.
