# F-Droid dependency audit

- **Issue:** #109 — Verify no non-free transitive dependencies in the release APK
- **Last verified:** 2026-12-01, against an unsigned release build of master
  at `18ca715` (Citta 0.3.0+4)
- **Toolchain:** Flutter 3.44.5, Java 17, AGP 8.11.1, Kotlin 2.2.20,
  fdroidserver 2.4.6 with the F-Droid SUSS signatures of that day
- **Used by:** #115 (anti-features review), #116 (F-Droid build recipe),
  #117 (F-Droid submission)

## Result

**No non-free dependencies.** Nothing in the release runtime classpath or in
`citta/pubspec.lock` comes from Google Play Services, Firebase, Play Core,
an analytics or crash-reporting SDK, or an ad SDK. `fdroid scanner` reports
0 problems for the release APK and for the source tree.

The audit found one problem, and it is now fixed. `citta/pubspec.lock` was
git-ignored, so F-Droid's source scan failed with **"dependency file without
lock at citta/pubspec.yaml"**. The lockfile is now committed (see
[Scanner results](#scanner-results)).

## Release runtime classpath

Listed with
`./gradlew -q app:dependencies --configuration releaseRuntimeClasspath`
(from `citta/android`, after one Flutter build has generated the wrapper).

### Flutter plugins (Android modules)

| Plugin | Version | Licence |
| --- | --- | --- |
| audio_session | 0.1.25 | MIT |
| file_picker | 8.3.7 | MIT |
| flutter_plugin_android_lifecycle | 2.0.35 | BSD-3-Clause |
| flutter_secure_storage | 10.3.4 | BSD-3-Clause |
| jni | 1.2.1 | BSD-3-Clause |
| jni_flutter | 1.1.0 | BSD-3-Clause |
| just_audio | 0.9.46 | MIT |
| package_info_plus | 9.0.1 | BSD-3-Clause |
| path_provider_android | 2.3.1 | BSD-3-Clause |
| share_plus | 10.1.4 | BSD-3-Clause |
| wakelock_plus | 1.5.2 | BSD-3-Clause |

`path_provider_android` reaches Android through `jni`/`jni_flutter`, so it
has no Gradle module of its own in the tree. `jni` builds its native library
(`libdartjni.so`) from source with CMake.

### Notable transitive libraries

| Library | Pulled in by | Licence |
| --- | --- | --- |
| `io.flutter:flutter_embedding_release` and the `*_release` engine artifacts | Flutter | BSD-3-Clause |
| `androidx.*` (core, lifecycle, media, window, fragment, exifinterface, startup, profileinstaller, ...) | plugins, Flutter | Apache-2.0 |
| `androidx.media3:media3-*` 1.4.1 (ExoPlayer, incl. dash/hls/smoothstreaming) | just_audio | Apache-2.0 |
| `com.google.guava:guava` 33.0.0-android, `failureaccess` | media3 | Apache-2.0 |
| `com.google.crypto.tink:tink-android` 1.21.0 | flutter_secure_storage | Apache-2.0 |
| `com.google.code.gson:gson` 2.13.2 | Tink | Apache-2.0 |
| `com.google.errorprone:error_prone_annotations` 2.41.0 | Tink, Guava | Apache-2.0 |
| `com.google.code.findbugs:jsr305` 3.0.2 | Tink | BSD-3-Clause |
| `com.getkeepsafe.relinker:relinker` 1.4.5 | Flutter embedding | Apache-2.0 |
| `org.jspecify:jspecify` 1.0.0 | exifinterface | Apache-2.0 |
| `org.jetbrains.kotlin:kotlin-stdlib*`, `org.jetbrains.kotlinx:kotlinx-coroutines-*` | Kotlin, AndroidX | Apache-2.0 |
| `org.jetbrains:annotations` | Kotlin | Apache-2.0 |

The `com.google.*` groups above are Google's open-source libraries, not
Play Services. F-Droid accepts them.

### Denylist checked

None of these groups (or their subgroups) appear:

`com.google.android.gms`, `com.google.firebase`, `com.google.android.play`,
`com.google.android.datatransport`, `com.google.android.recaptcha`,
`com.google.mlkit`, `com.google.android.ads`, `com.google.android.ump`,
`com.google.android.libraries`, `com.google.ads`,
`com.android.billingclient`, `com.android.installreferrer`,
`com.crashlytics`, `io.fabric`, `com.huawei.hms`, `com.huawei.agconnect`,
`io.sentry`, `com.bugsnag`, `com.facebook.android`, `com.onesignal`,
`com.appsflyer`, `com.adjust`, `com.mixpanel`, `com.amplitude`,
`com.datadoghq`, `com.newrelic`, `com.instabug`, `com.microsoft.appcenter`,
`io.branch`, `com.google.android.vending`, `com.flurry`,
`com.yandex.android`, `io.appmetrica`, `com.tencent.bugly`.

Only the Facebook SDK group is listed, not all of `com.facebook`: Fresco,
SoLoader and React Native are free.

No Dart package from the matching list (`firebase_*`, `cloud_firestore`,
`cloud_functions`, `google_mobile_ads`, `google_sign_in`,
`google_maps_flutter`, `google_mlkit_*`, `google_ml_kit`, `in_app_purchase`,
`in_app_review`, `play_install_referrer`, `sentry`,
`bugsnag_flutter`, `google_api_availability`, `facebook_app_events`,
`flutter_facebook_auth`, `onesignal_flutter`, `appsflyer_sdk`,
`mixpanel_flutter`, `amplitude_flutter`, `huawei_*`) is in
`citta/pubspec.lock`. Each name also matches its federated packages
(`in_app_purchase` matches `in_app_purchase_android`, `sentry` matches
`sentry_flutter`).

## Scanner results

| Target | Result |
| --- | --- |
| Release APK (`app-release.apk`, unsigned, SHA-256 `0da4342c48aa8533ef1f021700da42a0288a3626283a1bb151084ea36ee90244`) | 0 problems. The dexdump class scan finds no known non-free class, and the extra-signing-block check passes, which confirms #108's `dependenciesInfo` fix. |
| Source tree (clean `git archive` of master) | 1 error before this change: `dependency file without lock` at `citta/pubspec.yaml`. 0 problems with `citta/pubspec.lock` committed. |
| Each plugin's `android/` folder in the pub cache | 0 problems (see the note on `jni` below). |

`jni-1.2.1/android` first showed 96 "binary" hits. All of them were CMake
output (`.cxx/`) that a local build writes into the shared pub cache. They are
not part of the published package, and a copy of the folder without `.cxx/`
scans clean.

## Notes for the F-Droid build (#116)

- The Flutter engine (`io.flutter:*_release`) is a prebuilt, BSD-licensed
  binary that Gradle downloads from Google's Flutter Maven repository
  (`storage.googleapis.com/download.flutter.io`). The Flutter Gradle plugin
  adds that repository, so it is not in Citta's Gradle files and the scanner
  doesn't flag it. F-Droid builds Flutter apps through its `flutter` srclib;
  the recipe should use that.
- Build unsigned with `CITTA_ALLOW_UNSIGNED=1` (issue #112). F-Droid signs
  the APK itself, or verifies it against ours for reproducible builds.
- `pubspec.lock` pins every Dart and plugin version, so F-Droid builds what
  CI builds. A Flutter upgrade or a `pubspec.yaml` change may rewrite it on
  `flutter pub get`; commit the new lock in the same change, or CI's
  `--enforce-lockfile` fails.

## Automated guard

`citta/test/platform/nonfree_dependencies_test.dart` checks the denylists
above against:

- the committed `citta/pubspec.lock`, on every `flutter test` run. CI runs
  `flutter pub get --enforce-lockfile`, so it fails rather than quietly
  rewriting a lock that is out of date with `pubspec.yaml`.
- `citta/build/release-runtime-classpath.txt`, which CI's `build` job (every
  push) and release pipeline (the build being published, or dry-run) write
  with the Gradle command above and then check. CI sets
  `CITTA_REQUIRE_CLASSPATH_REPORT=1`, so a missing report fails there.
  Locally the test skips unless that file exists, and it trusts whatever is
  there: regenerate it after changing dependencies.

It also checks that `pubspec.lock` is tracked and not ignored by the
repository's `.gitignore` rules, and that both CI jobs keep the two steps.

Limits:

- The denylists only catch the known non-free groups and packages.
- The Gradle report lists Maven coordinates. A plugin that bundles a
  prebuilt AAR or JAR (`implementation(files("libs/x.aar"))`) shows up only
  as `project :plugin`, so the guard can't see what's inside it.
  `fdroid scanner` on the APK (dexdump class scan) does catch that.

So run `fdroid scanner` again (below) before each F-Droid submission or
major dependency change.

## Re-running the audit

From the repository root. fdroidserver isn't installed system-wide; `uvx`
runs it from uv's cache. The scanner needs `dexdump` from the Android SDK
build-tools, found through `ANDROID_HOME`.

```sh
# 1. Unsigned release build (no key.properties needed).
cd citta
CITTA_ALLOW_UNSIGNED=1 ../scripts/flutter-pinned.sh build apk --release

# 2. Release runtime classpath (Java 17 from citta/mise.toml).
eval "$(mise env -s bash)"
(cd android && ./gradlew -q app:dependencies \
  --configuration releaseRuntimeClasspath > ../build/release-runtime-classpath.txt)
../scripts/flutter-pinned.sh test test/platform/nonfree_dependencies_test.dart

# 3. Scan the APK, with fresh signatures (-r); -e exits non-zero on problems.
ANDROID_HOME=~/Android/Sdk uvx --from fdroidserver \
  fdroid scanner -v -r -e build/app/outputs/flutter-apk/app-release.apk
```

Flutter's build may add `android.builtInKotlin`/`android.newDsl` lines to
`citta/android/gradle.properties`; revert them, don't commit them.

To scan the source tree: `fdroid scanner` only takes an app ID with F-Droid
metadata, or an APK path, so outside an F-Droid data repository call its
scanner on a clean export directly:

```python
# scan_src.py — run as:
#   uv run --no-project --with fdroidserver python -I scan_src.py <dir>...
import argparse, sys
from fdroidserver import common, scanner

options = argparse.Namespace(verbose=True, json=True, refresh_scanner=False)
common.get_options = lambda: options  # makes scan_source log each problem
common.get_config()
total = 0
for d in sys.argv[1:]:
    store = scanner.MessageStore()
    total += scanner.scan_source(d, json_per_build=store)
    print(d, store.errors, store.warnings)
print("problems:", total)
```

Export the tree with `git archive HEAD | tar -x -C <dir>` so that local
build output isn't scanned. #116's `fdroid build` repeats this scan
formally.
