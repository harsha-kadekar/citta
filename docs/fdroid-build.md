# Building Citta on F-Droid

- **Issues:** #110 — Pin the Flutter SDK version for reproducible source
  builds; #116 — Test the F-Droid build locally with fdroidserver; #111 —
  Make release builds reproducible (F-Droid developer-signed APK)

F-Droid builds every release from source, on its own build server. That server
has no mise, so it can't use `scripts/flutter-pinned.sh`. This page describes
how F-Droid's recipe still builds each tag with exactly the Flutter version the
tag pins, explains the recipe for the fdroiddata merge request, and shows how
to run that recipe locally with fdroidserver.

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
| F-Droid | The recipe in `fdroid/metadata/com.hkadekar.citta.yml` takes the Flutter srclib, then checks out the tag named in `citta/mise.toml` at the commit being built. |

So a clean checkout of a release tag names one exact Flutter version. F-Droid
builds that tag with that version, without anyone editing fdroiddata when Flutter
is bumped. The fdroiddata recipe never names a Flutter version itself, so
auto-update (which copies the last build entry onto each new tag) can't leave a
stale one behind. Apps such as FluffyChat use the same pattern, reading their
own version file.

Tags before the first release whose `citta/mise.toml` pins Flutter (`v0.1.0`
to `v0.3.0`, which pin only Java there) fail the recipe's pin check, so F-Droid
should start from a later tag.

## The recipe

The recipe is the `Builds` entry of
[`fdroid/metadata/com.hkadekar.citta.yml`](../fdroid/metadata/com.hkadekar.citta.yml),
the metadata file for the fdroiddata merge request (issue #116). That file is
the only copy: this page explains it but doesn't repeat it. `versionName`,
`versionCode` and `commit` there are placeholders: use the first release tag
F-Droid should build, and keep `CurrentVersion`/`CurrentVersionCode` equal to
that version and its highest versionCode (see
[One APK per ABI](#one-apk-per-abi)).

**Before the fdroiddata merge request, cut that release.** The placeholder
`v0.4.0` doesn't exist yet, and no existing tag can be built: `v0.1.0` to
`v0.3.0` pin no Flutter in `citta/mise.toml` and have no
`citta/pubspec.lock`. So tag the first release that has both (see
[RELEASING.md](RELEASING.md)), set the build entry to it, check it with
`scripts/fdroid-local-build.sh --ref vX.Y.Z`, and only then submit the file.
That release must also come from the reproducible `release` job (#111), so
tag it only after #111 is merged: `Binaries` applies to every build entry,
and an APK built the old way (in the runner's workspace) can never match
F-Droid's build.

### One APK per ABI

F-Droid asked for one APK per ABI instead of a universal one (fdroiddata
merge request !64185, issue #214): each is about 25 MB, against 62 MB for
the universal APK, which carries every ABI's native code. F-Droid has no
split support of its own, so the newest version has three build entries,
identical except for:

| Entry | `versionCode` | Builds | `output` and `binary` |
|---|---|---|---|
| armeabi-v7a | `N * 10 + 1` | `--split-per-abi --target-platform=android-arm` | `app-armeabi-v7a-release.apk` |
| arm64-v8a | `N * 10 + 2` | `--split-per-abi --target-platform=android-arm64` | `app-arm64-v8a-release.apk` |
| x86_64 | `N * 10 + 3` | `--split-per-abi --target-platform=android-x64` | `app-x86_64-release.apk` |

`N` is the `+N` build number of `citta/pubspec.yaml`. Gradle sets the same
codes (`abiCodes` in `citta/android/app/build.gradle.kts`, replacing
Flutter's own `1000 * digit + N`), and `VercodeOperation` (`10 * %c + 1`,
`+ 2`, `+ 3`) makes F-Droid's auto-update add all three entries for each new
tag. `CurrentVersionCode` is the highest of them. Because the ABI digit comes
last, every APK of a release outranks every APK of the one before
([RELEASING.md](RELEASING.md#versioning-rules)).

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
  be checked out also fails the build. fdroidserver runs the `prebuild`
  lines under `bash -e -u -o pipefail`, so a failing `grep` or checkout stops
  the build; fdroiddata's reviewer asked us not to add `|| exit 1` (#212). A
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
  `fdroid build` shows it (it didn't flag any, see below).
  This needs `citta/pubspec.lock` committed, which it is since #109. The
  step fails on any tag without that file, so before choosing the first tag
  F-Droid builds (the build entry's `commit`), check that
  `git ls-tree <tag> citta/pubspec.lock` prints the file.
- **`CITTA_ALLOW_UNSIGNED=1`**: F-Droid builds an unsigned release and
  checks it against ours (see [Reproducible builds](#reproducible-builds)).
  Without this, the Gradle build refuses a release build that has no
  `android/key.properties`.
- **`binary` / `AllowedAPKSigningKeys`**: for each build entry, F-Droid
  downloads the GitHub release's APK for that ABI
  (`app-<abi>-release.apk`, from the entry's `binary:` URL; `%v` is the
  `versionName`). A single top-level `Binaries` URL can't name three APKs.
  It copies that APK's signature onto its own unsigned build, and
  publishes that only if it verifies and the signer is the release key in
  `AllowedAPKSigningKeys` ([android-signing-key.md](android-signing-key.md)).
  F-Droid users then get our signature, so they can switch between F-Droid
  and GitHub or Play builds without reinstalling. If the builds differ, that
  version fails to build on F-Droid; it does not fall back to F-Droid's key.
- **`AutoUpdateMode` / `UpdateCheckMode`**: F-Droid finds new `vX.Y.Z` tags and
  reads the version from `citta/pubspec.yaml`, as
  [RELEASING.md](RELEASING.md) describes.

`citta/test/platform/flutter_version_pin_test.dart` runs this recipe's own pin
and checkout lines against `citta/mise.toml`. It checks that they pick the same
version as the test's `miseFlutterPin`, which mirrors the wrapper's parsing and
is checked against the wrapper's own cases. It also checks that the recipe
never hardcodes a Flutter tag or runs a `flutter` or `dart` other than the
srclib's. `citta/test/platform/fdroid_metadata_test.dart` keeps the rest of
the metadata file consistent with the repo (license, app name, repository,
current version, one entry per ABI). The tests read the newest version's
`Builds` entries.
When you change the recipe, keep each list item an unquoted
one-line command with no trailing comment, which is the form the tests (and
later tooling such as #111's) read.

## Testing the build locally

`scripts/fdroid-local-build.sh` runs the recipe through
[fdroidserver](https://gitlab.com/fdroid/fdroidserver) on your machine, the
way F-Droid's build server does. Run it before opening the fdroiddata merge
request and after any change to the recipe or the Android build.

You need `uvx` (the script runs `uvx --from fdroidserver fdroid`; set
`FDROID` to use another install), mise with `citta/mise.toml`'s Java
installed, an Android SDK (`$ANDROID_HOME`, default `~/Android/Sdk`) with a
build-tools version that has `apksigner`, `aapt2` and `zipalign`, git, network access, and about 4 GB of free disk for the
work dir (the first run filled 3.8 GB), plus Gradle's own cache.

```sh
scripts/fdroid-local-build.sh                # build HEAD's arm64-v8a APK
scripts/fdroid-local-build.sh --ref v0.4.1   # build a tag
scripts/fdroid-local-build.sh --abi x86_64   # another ABI's APK (an emulator)
scripts/fdroid-local-build.sh --install      # also install it on a device
```

What it does:

1. Shallow-clones fdroiddata into the work dir
   (`~/.cache/citta-fdroid` by default, `--workdir` to change it; it refuses
   a directory inside the repository, or inside the main checkout when run
   from a linked worktree). Only fdroiddata's `config/` (the
   valid categories) and `srclibs/` (the Flutter srclib) are used.
2. Runs `fdroid readmeta` and `fdroid lint com.hkadekar.citta` on
   `fdroid/metadata/com.hkadekar.citta.yml` as committed at the ref being
   tested (the working tree's copy only if the ref predates the file).
3. Points the `--abi` ABI's newest enabled build entry (arm64-v8a by
   default) at that ref, cloned from this checkout, with the `versionName`
   from the ref's `citta/pubspec.yaml` and versionCode `N * 10` plus the
   ABI's digit (`--emit-metadata` prints this file). A ref from before
   #214, whose recipe has one universal entry, builds that entry with
   versionCode `N`. It then runs
   `fdroid build -v --no-tarball com.hkadekar.citta:<versionCode>`. Both the source and
   the recipe come from the ref, so commit a recipe change before testing it.
   The ref must be on a branch or tag, because fdroidserver only fetches
   those into its reused clone.
4. Prints the unsigned APK's path and package line, under
   `<workdir>/env/unsigned/`.
5. With `--install`: signs a copy of the APK with a throwaway key (made once
   in `<workdir>/throwaway-key/` and reused, never the release key),
   installs it with `adb install -r -d` (so a later or older throwaway
   build replaces it), and launches it. Uninstall any other Citta build
   (Play, GitHub or F-Droid) first, because Android refuses an update signed
   with a different key.

Gradle runs on the Java the working tree's `citta/mise.toml` pins (17), even
with `--ref`: it stands in for the build server's JDK, which no ref
controls. With the host's newer
default JDK (25), Gradle 8.14 fails before it starts. F-Droid's build server
brings its own JDK. If its default ever becomes too new for the Gradle that
Flutter uses, the recipe will need to install a supported one.

### Result of the first local build (issue #116)

Run on 2026-12-07 with fdroidserver 2.4.6. It built the commit that added
the metadata file and this script (on top of `9a18c45`, so app version
`0.3.0+4`) with the recipe as committed in that commit:

- `fdroid readmeta` and `fdroid lint` pass with no errors.
  Lint has to run with fdroiddata's `config/categories.yml`: without it, it
  rejects every category. `fdroid readmeta` over the whole fdroiddata tree
  can fail on other apps' metadata when the fdroidserver release is older
  than fdroiddata, which is why the script runs it on Citta's file alone.
- The Flutter srclib checked out the pinned `3.44.5`.
  `pub get --enforce-lockfile` passed in both `prebuild` and `build`.
- The source scan removed files only from `citta/.pub-cache` (gradle wrapper
  jars, WebAssembly and other binaries in packages' examples and devtools
  extensions), which `scandelete` allows. It warned about Roboto `.ttf`
  fonts in `provider`'s devtools extension. Nothing the build needs was
  removed, and the build went on.
- fdroidserver deletes the `signingConfigs` block from
  `citta/android/app/build.gradle.kts` before building. The build still
  works because the release `buildType` names that config only when
  `android/key.properties` exists. `fdroid_metadata_test.dart` keeps it that
  way.
- `fdroid build` succeeded. `unsigned/com.hkadekar.citta_4.apk` (61 MB) is
  package `com.hkadekar.citta`, versionCode 4, versionName 0.3.0, target
  SDK 36, label "Citta". It has native code for `arm64-v8a`,
  `armeabi-v7a` and `x86_64`, and it is unsigned (no APK signing block, so no
  dependency-info block either).
- No recipe change was needed.
- **Still to do by hand:** install and run that build on a phone
  (`scripts/fdroid-local-build.sh --install` with the phone attached).

## Reproducible builds

F-Droid publishes our signed APK only when the APK it builds from the tag is
identical to it apart from the signature (issue #111). A clean build of a
commit is byte-for-byte repeatable when it runs at the same paths: no
timestamps, file order or baseline profile differ. But the APK depends on
two paths:

| What changes | Where it shows up |
| --- | --- |
| The directory the app is built in | `lib/*/libapp.so`, the compiled Dart code, holds the absolute path of the generated `dart_plugin_registrant.dart`. |
| The Android SDK path (`ANDROID_HOME`) | `lib/*/libdartjni.so` (native code of the `jni` package, which `path_provider_android` pulls in) gets a different GNU build ID (the NDK it is compiled with lives under the SDK path). |

Neither can be fixed in this repo (one comes from the Flutter tool, the other
from a dependency's CMake build), so every release is built at the paths
F-Droid's build server uses:

- the app in `/home/vagrant/build/com.hkadekar.citta`,
- the Flutter srclib in `/home/vagrant/build/srclib/flutter`,
- the Android SDK at `/opt/android-sdk`. Only the path string matters: a
  symlink to an SDK elsewhere gives the same APK.

`scripts/fdroid-repro-build.sh` builds a ref that way. It clones the ref
into `/home/vagrant/build/com.hkadekar.citta` (which must not exist yet) and
Flutter into the srclib path. It then runs the `prebuild` and `build` lines
of the newest enabled entry in
[`fdroid/metadata/com.hkadekar.citta.yml`](../fdroid/metadata/com.hkadekar.citta.yml)
for the ABI given with `--abi` (the one whose `output` is
`app-<abi>-release.apk`; without `--abi` it refuses a newest version with
more than one entry), as committed at the ref, the way fdroidserver runs them: joined with `; `
under `bash -e -u -o pipefail`, with `$$flutter$$` filled in and
`SOURCE_DATE_EPOCH` set to the commit time. With `--key-properties FILE` it
signs the build with that key, and it removes its copy of the file afterwards.
It drops the caller's `PUB_CACHE`, `FLUTTER_ROOT`, `CITTA_ALLOW_UNSIGNED`
and NDK variables (a GitHub runner sets several `ANDROID_NDK*` ones), and at
the default build root it refuses to run unless `ANDROID_HOME` is
`/opt/android-sdk`.

The tag-triggered `release` job in `.github/workflows/ci.yml` uses it,
through the steps in `.github/workflows/release-pipeline.yml`. They run once
per ABI, in parallel legs, each building and checking only its own APK:

1. It points `/opt/android-sdk` at the runner's SDK and builds the tag,
   signed with the release key. The privacy-manifest and signing-key checks
   run on that build. So does a check that the unstripped native libraries
   name the NDK headers under `/opt/android-sdk`, not the runner's real SDK
   path: both CI builds use the same SDK, so a tool that resolved the
   symlink would leave them equal to each other but not to F-Droid's. (A
   local build showed that the symlink path is what gets recorded.)
2. It stops the Gradle and Kotlin daemons, deletes that build, the Flutter srclib and
   the signing key, and builds the tag again, unsigned and cold, from fresh
   clones, as F-Droid will. (Gradle's download cache in `~/.gradle` is
   kept.)
3. It runs `apksigcopier compare <signed> --unsigned <unsigned>`, the check
   F-Droid runs, and hands the signed APK on only if it passes.
4. Once all three legs pass, the `publish` job creates the GitHub Release
   with the three `app-<abi>-release.apk` files and `app-debug.apk`, and no
   universal APK. If any leg fails, nothing is published. A release that
   isn't reproducible never reaches GitHub.

A [release dry run](RELEASING.md#release-dry-run) runs these steps on any
ref without a tag push, signed with a throwaway key, and never publishes. Run it
before tagging, so the tag's first comparison isn't the first one ever.

`citta/test/platform/reproducible_build_test.dart` keeps the job, the
script and the metadata in line, and runs the script against a fake Flutter.

To check reproducibility yourself, build a ref twice and compare. Without
root, use another build root and a symlinked SDK. The two builds then match
each other but not F-Droid's, because the paths differ:

```sh
rm -f /tmp/android-sdk && ln -s ~/Android/Sdk /tmp/android-sdk   # your real SDK
export ANDROID_HOME=/tmp/android-sdk CITTA_BUILD_ROOT=/tmp/citta-repro
REF=HEAD                                 # or a release tag, e.g. vX.Y.Z
rm -rf /tmp/citta-repro                  # start each build cold
ABI=arm64-v8a                            # or armeabi-v7a, x86_64
scripts/fdroid-repro-build.sh --abi "$ABI" --ref "$REF" --out "/tmp/one/app-$ABI-release.apk"
rm -rf /tmp/citta-repro
scripts/fdroid-repro-build.sh --abi "$ABI" --ref "$REF" --out "/tmp/two/app-$ABI-release.apk"
cmp "/tmp/one/app-$ABI-release.apk" "/tmp/two/app-$ABI-release.apk" && echo identical
```

Deleting the whole build root also deletes the Flutter srclib, so each
build clones Flutter and downloads its engine again, as F-Droid does.

Run it with the Java `citta/mise.toml` pins (17) on `PATH` and in
`JAVA_HOME`, for the reason given under
[Testing the build locally](#testing-the-build-locally). With
`CITTA_FLUTTER_GIT` set to a local Flutter git checkout (such as mise's
install), the srclib is cloned from there instead of GitHub.

The script runs the recipe from this repository, at the ref. F-Droid runs
the copy in fdroiddata. Keep that copy identical to
`fdroid/metadata/com.hkadekar.citta.yml`: if an fdroiddata reviewer changes
it (adding `ndk:`, say), bring the change back here in a PR, or CI's
comparison stops speaking for F-Droid's build.

The script also skips two fdroidserver steps that edit the source:

- It doesn't delete the `signingConfigs` block from
  `citta/android/app/build.gradle.kts`. An unsigned build never uses that
  block, because it exists only with `android/key.properties` (#116's result
  below).
- It doesn't run the source scan. On F-Droid the scan deletes flagged files
  under `scandelete` paths between `prebuild` and `build`. In
  `citta/.pub-cache` those are binaries in packages' examples and devtools
  extensions (#116's result below). The app build doesn't use them, so the
  APK is the same. But a dependency that started to need such a file would
  fail only on F-Droid. `scripts/fdroid-local-build.sh` runs the scan.

`scripts/fdroid-local-build.sh` leaves `Binaries` and every entry's `binary`
out of the metadata it builds with. It builds at other paths, often at a ref that isn't released,
so a comparison with the release APK would always fail.

If the `release` job fails at the comparison, run `diffoscope` (or unzip
both APKs and `cmp` the files) on the two APKs to find what differs. Fix the
cause and cut a new release with a higher build number
([RELEASING.md](RELEASING.md)). Never re-push the tag.

**Not yet confirmed against F-Droid itself.** The CI comparison proves that
two clean builds at F-Droid's paths agree. It can't prove that F-Droid's
build server matches CI's in everything else: its JDK (Debian's OpenJDK 17,
not Temurin 17), the NDK path under `/opt/android-sdk`, and its fdroidserver
steps. The first F-Droid build of a release will show it. If F-Droid reports
a mismatch, its build log has the diff.

## Bumping Flutter

Bump `citta/mise.toml` and every `flutter-version` in `.github/workflows/`
together, as the [README](../README.md) says. F-Droid follows the new pin from
the next tag onward. Nothing in fdroiddata needs to change. Keep the pin in its
current form (`flutter = "x.y.z"`, double-quoted, in `[tools]`), because both
the wrapper and the recipe read exactly that.

## What later issues can rely on

- **#111 (reproducible builds):** done; see
  [Reproducible builds](#reproducible-builds).
- **#116 (local fdroidserver build):** done; see
  [Testing the build locally](#testing-the-build-locally).
