# Building Citta on F-Droid

- **Issue:** #110 — Pin the Flutter SDK version for reproducible source builds

F-Droid builds every release from source, on its own build server. That server
has no mise, so it can't use `scripts/flutter-pinned.sh`. This page describes
how F-Droid's recipe still builds each tag with exactly the Flutter version the
tag pins, and holds the draft recipe for the fdroiddata merge request.

## One Flutter pin for everything

`citta/mise.toml` is the only place the Flutter version is set:

```toml
[tools]
flutter = "3.44.5"
```

Every build reads it:

| Build | How it gets that Flutter |
| --- | --- |
| Local runs, agents, the Flutter skills | `scripts/flutter-pinned.sh` runs the Flutter mise resolves from `citta/mise.toml`, and refuses any other version. |
| CI (`.github/workflows/ci.yml`) | Each `subosito/flutter-action` step sets the same `flutter-version`. A test fails if they differ. |
| F-Droid | The recipe below takes the Flutter srclib, then checks out the tag named in `citta/mise.toml` at the commit being built. |

So a clean checkout of a release tag names one exact Flutter version. F-Droid
builds that tag with that version, without anyone editing fdroiddata when Flutter
is bumped. The fdroiddata recipe never names a Flutter version itself, so
auto-update (which copies the last build entry onto each new tag) can't leave a
stale one behind. Apps such as FluffyChat use the same pattern, reading their
own version file.

Tags before the first release whose `citta/mise.toml` pins Flutter (`v0.1.0`
to `v0.3.0`, which pin only Java there) fail the recipe's pin check, so F-Droid
should start from a later tag.

## Draft recipe

The `Builds` entry for `metadata/com.hkadekar.citta.yml` in fdroiddata.
`versionName`, `versionCode` and `commit` are examples: use the first release
tag F-Droid should build. This is a draft until #116 runs it through a local
`fdroid build`.

<!-- fdroid-recipe:start -->
```yaml
Builds:
  - versionName: 0.4.0
    versionCode: 5
    commit: v0.4.0
    subdir: citta
    output: build/app/outputs/flutter-apk/app-release.apk
    srclibs:
      - flutter@stable
    prebuild:
      - FLUTTER_VERSION=$(awk -F'"' '/^[ \t]*\[[^]]*\]/ {t=$0} t ~ /^[ \t]*\[[ \t]*tools[ \t]*\]/ && /^[ \t]*flutter[ \t]*=[ \t]*"[^"]+"/ {print $2; exit}' mise.toml)
      - FLUTTER_VERSION=${FLUTTER_VERSION%-stable}
      - echo "$FLUTTER_VERSION" | grep -Eqx '[0-9]+\.[0-9]+\.[0-9]+' || exit 1
      - git -C $$flutter$$ checkout -f "$FLUTTER_VERSION" || exit 1
      - $$flutter$$/bin/flutter config --no-analytics
      - export PUB_CACHE=$(pwd)/.pub-cache
      - $$flutter$$/bin/flutter pub get --enforce-lockfile
    scandelete:
      - citta/.pub-cache
    build:
      - export PUB_CACHE=$(pwd)/.pub-cache
      - export CITTA_ALLOW_UNSIGNED=1
      - $$flutter$$/bin/flutter pub get --enforce-lockfile
      - $$flutter$$/bin/flutter build apk --release

AutoUpdateMode: Version
UpdateCheckMode: Tags ^v[0-9.]+$
UpdateCheckData: citta/pubspec.yaml|version:\s.+\+(\d+)|.|version:\s(.+)\+
```
<!-- fdroid-recipe:end -->

What each part does:

- **`subdir: citta`**: the Flutter app lives in `citta/`, so `prebuild` and
  `build` run there and read `mise.toml` from it.
- **`srclibs: flutter@stable`**: fdroidserver clones Flutter and exposes its
  path as `$$flutter$$`. `stable` is only the starting point. The next steps
  move it to the pinned tag.
- **The first four `prebuild` lines** read `flutter = "<version>"` from the
  `[tools]` table of `mise.toml`, the form `scripts/flutter-pinned.sh` reads
  (mise's optional `-stable` suffix is dropped). They then check out that
  Flutter tag. Unless the pin is an exact `x.y.z` version, the `grep` fails
  the build. An empty or failed `awk` read fails there too. A tag that can't
  be checked out also fails the build. The `grep` and the checkout both end in
  `|| exit 1`, so they stop the build even under a shell without `-e`. A
  missing pin, a channel such as `stable`, or a branch name can therefore never
  make it build with whatever `stable` points to that day. (The wrapper
  refuses those too, when Flutter reports a different version.) The `awk`
  uses plain `[ \t]` rather than POSIX character classes, so it behaves the
  same in mawk, gawk and busybox awk.
- **`pub get --enforce-lockfile`** installs exactly the package versions in
  `citta/pubspec.lock`. It runs again in `build`, so the versions the build
  resolves are checked against the lockfile even though the build's own
  implicit `pub get` would not check them. That rerun doesn't restore or
  verify files the source scan (`scandelete`) removed from
  `citta/.pub-cache`. If the scan flags files a package needs, #116's local
  `fdroid build` will show it.
  This needs `citta/pubspec.lock` committed. Today `citta/.gitignore` ignores
  it, and the work for #109 is adding it. The step fails on any tag without
  that file, so before choosing the first tag F-Droid builds (the `commit`
  above), check that `git ls-tree <tag> citta/pubspec.lock` prints the
  file.
- **`CITTA_ALLOW_UNSIGNED=1`**: F-Droid builds an unsigned release and signs
  it itself (or, after #111, checks it against ours). Without this, the Gradle
  build refuses a release build that has no `android/key.properties`.
- **`AutoUpdateMode` / `UpdateCheckMode`**: F-Droid finds new `vX.Y.Z` tags and
  reads the version from `citta/pubspec.yaml`, as
  [RELEASING.md](RELEASING.md) describes.

`citta/test/platform/flutter_version_pin_test.dart` runs this recipe's own pin
and checkout lines against `citta/mise.toml`. It checks that they pick the same
version as the test's `miseFlutterPin`, which mirrors the wrapper's parsing and
is checked against the wrapper's own cases. It also checks that the recipe
never hardcodes a Flutter tag or runs a `flutter` or `dart` other than the
srclib's. If you change the recipe here, keep the `fdroid-recipe` markers, and
keep each list item an unquoted one-line command with no trailing comment,
which is the form the test reads.

## Bumping Flutter

Bump `citta/mise.toml` and every `flutter-version` in `.github/workflows/`
together, as the [README](../README.md) says. F-Droid follows the new pin from
the next tag onward. Nothing in fdroiddata needs to change. Keep the pin in its
current form (`flutter = "x.y.z"`, double-quoted, in `[tools]`), because both
the wrapper and the recipe read exactly that.

## What later issues can rely on

- **#111 (reproducible builds):** every tag from now on fixes one Flutter
  version. CI, local builds and F-Droid all build with it, so two independent
  builds of a tag use the same SDK. #111 still has to remove the other sources
  of non-determinism, such as paths, timestamps and the Gradle/Java setup.
- **#116 (local fdroidserver build):** the draft recipe above is the starting
  point for `metadata/com.hkadekar.citta.yml`. Validate it with
  `fdroid readmeta`, `fdroid lint` and `fdroid build`, and update this page
  with anything that has to change.
