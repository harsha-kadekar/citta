# Releasing Citta

- **Issues:** #107 — Define release versioning and tagging rules;
  #178 — Release dry run

F-Droid and Google Play reject an upload whose `versionCode` has already been
used, and F-Droid's auto-update finds new releases by matching git tags
against the version in `citta/pubspec.yaml`. A release that breaks either rule
can't be shipped to a store without cutting another one, so each release
follows the rules and the checklist below.

## Versioning rules

The single source of truth is the `version:` line in `citta/pubspec.yaml`:

```yaml
version: 0.3.0+4
#        ^^^^^ ^
#        |     +-- build number N → Android versionCode (N * 10 + ABI digit)
#        +-------- X.Y.Z         → Android versionName
```

Gradle reads both through `flutter.versionName` and `flutter.versionCode`
(`citta/android/app/build.gradle.kts`). Don't set them anywhere else.

A release builds one APK per ABI (issue #214), and Gradle gives each its own
versionCode: `N * 10` plus the ABI's digit, so `+6` builds 61, 62 and 63.

| APK | ABI | versionCode |
|---|---|---|
| `app-armeabi-v7a-release.apk` | 32-bit ARM, older phones | `N * 10 + 1` |
| `app-arm64-v8a-release.apk` | 64-bit ARM, most phones | `N * 10 + 2` |
| `app-x86_64-release.apk` | x86_64, emulators and Chromebooks | `N * 10 + 3` |

The ABI digit comes last so every APK of a release has a higher code than
every APK of the one before, which F-Droid needs to offer it as an update.
A universal build (`flutter build apk` with no split) or an app bundle for
Google Play has no ABI and gets `N * 10` (60 for `+6`). That is above every
APK of earlier releases, so a phone with any of them can update to it, but
below the same release's split APKs: a phone with F-Droid's 0.4.1 (62) gets
Play's build from the next release on. GitHub releases carry only the split
APKs.

1. **Every release bumps the `+N` build number.** It must be higher than the
   build number of every earlier release, and it's never reused, not even for
   a release that was pulled or never reached a store. Increase it by 1 per
   release.
2. **`X.Y.Z` follows semantic versioning.** Bump the patch for fixes only, the
   minor for new features, and the major for breaking changes to stored data
   or behavior. While the app is `0.y.z`, a breaking change may bump the
   minor instead.
3. **Tag `vX.Y.Z` on the commit that sets that version.** The tag name is
   `v` followed by exactly the `X.Y.Z` part of `version:`, with no build
   number. The tag goes on the version-bump commit as it was merged to
   `master`. Use an annotated tag (`git tag -a`). Nothing checks this, and
   `v0.1.0`–`v0.3.0` are lightweight tags from before these rules.
4. **Tags are immutable.** Never move, delete or re-push a published tag. If a
   release is broken, fix it in a new release with a new version and a higher
   build number.

`scripts/check-release-version.sh <tag>` enforces rules 1 and 3. It reads
`citta/pubspec.yaml` at the tagged commit, and it fails when:

- the tag isn't `v<X.Y.Z>`
- the version has no `+N`
- `N` isn't higher than the build number at every earlier `v*` tag reachable
  from it
- any other `v*` tag, on any branch, already uses build number `N`

On a tag push, the `release` job in `.github/workflows/ci.yml` runs it first
(its steps live in `.github/workflows/release-pipeline.yml`),
before it builds or publishes anything. A bad tag therefore fails the release
instead of publishing an APK that a store will reject. A
[release dry run](#release-dry-run) skips it, because it has no tag.

Hotfixes are released from `master` like any other release. Avoid releasing
from a side branch. The check still catches a reused build number there, but a
side-branch release can end up with a lower build number than a newer
`master` release, and then it can't be installed as an update to it.

## Release dry run

The `release` job does a lot before it publishes, and a tag push is the only
event that publishes. To find a broken pipeline without using up a version
number, run the same pipeline by hand first:

```sh
gh workflow run ci.yml --ref master -f ref="$(git rev-parse HEAD)"
sleep 10  # until the new run is listed
gh run list --workflow ci.yml --event workflow_dispatch --branch master -L 3
gh run watch <run-id>   # the run you just started, by its creation time
```

Watch the run by its id: a bare `gh run watch` may pick the push run on
`master` instead. If the list doesn't show the new run yet, wait and list
again.

`--ref` picks the branch the workflow runs from, and its `test` and `build`
jobs check that branch's tip. Alongside them, the `release-dry-run` job
checks out the `ref` input (a branch, a tag or a full commit hash) and runs
every step on it, or on the same commit as `test` and `build` when there's
no input. A branch name is read when the `release-dry-run` job starts, so
pass a commit hash to dry-run exactly the commit you mean to tag. The commit
must contain the reproducible build (#111, commit `3761199`), so none of the
tags up to `v0.3.0` can be dry-run. The steps come from the workflow on
`--ref` but the scripts from the `ref` commit, so dry-run a commit on that
branch, not one from an older or unrelated history. A dry run doesn't run `flutter analyze`
or `flutter test` on the `ref` commit, only on the branch tip: make sure that
commit's own CI run on `master` is green too.

A dry run runs every step of the release up to publishing: the signed build
at F-Droid's paths, the non-free dependency, privacy-manifest, `readelf` and
signing-key checks, the cold unsigned rebuild and `apksigcopier compare`.
Two things differ from a real release:

- **It never sees the release key.** Both jobs call the same
  `.github/workflows/release-pipeline.yml`, but only the tag-push `release`
  job passes it the signing secrets. A dry run signs with a throwaway key it
  creates in the job, and `scripts/verify-release-key.sh` checks for that
  key instead.
- **It can't publish.** The dry-run job's token is read-only, and it calls
  the pipeline with `publish: false`, which skips the GitHub Release step and
  the tag version check (`scripts/check-release-version.sh`). A run started
  from a tag in the "Use workflow from" menu is still a dry run.

The pipeline builds one APK per ABI, so it works only on refs from issue
#214 on. On an older ref, such as `v0.4.0`, each leg stops at its first
check ("has no <abi> build entry"): that ref's recipe has one universal
entry and its scripts have no `--abi`.

Each ABI's leg uploads a `release-dry-run-<abi>` artifact, kept for 3 days,
even when a step fails: the throwaway-signed
`release-apk/app-<abi>-release.apk`, the unsigned
`release-check/unsigned/app-<abi>-release.apk` and `apksigcopier`'s output
in `release-check/apksigcopier-compare-<abi>.txt`. Download one with
`gh run download <run-id> -n release-dry-run-arm64-v8a`. Never attach these
APKs to a release.

## Store listing translations

Each supported app locale has a translated store listing (title, short and
full description) in `fastlane/metadata/android/<locale>/`. Where Google Play
supports the language, the directory uses Play's listing code from
[Translate and localize your app](https://support.google.com/googleplay/android-developer/answer/9844778),
such as `de-DE`, `pa` or `zh-CN`. Hebrew is the exception: its directory is
`he`, the code F-Droid apps use, where Play wants `iw-IL`. Play has no listing
language for `as`, `kok`, `mai`, `or`, `sa` and `tcy`, so those use the app's
own code and only F-Droid shows them. fastlane `supply` uploads every
directory under its metadata path and has no option to skip or rename a
language, so a Play upload must point it at a copy without those six and
with Hebrew renamed. Make the copy in a temporary directory, outside the
repository, so it can't be committed by accident:

```sh
cd "$(git rev-parse --show-toplevel)"
meta="$(mktemp -d)"
cp -r fastlane/metadata/android/. "$meta"/
rm -rf "$meta"/as "$meta"/kok "$meta"/mai "$meta"/or "$meta"/sa "$meta"/tcy
mv "$meta"/he "$meta"/iw-IL
fastlane supply --metadata_path "$meta" ...
rm -rf "$meta"
```

When you change the en-US listing text, make the same change in
every translated listing in the same PR. When you add an app locale, add
its listing too. `citta/test/platform/fastlane_metadata_test.dart` fails if a
locale has no listing, or if a translation drops a section or one of the
en-US numbers.

Changelogs and images exist for en-US only. F-Droid shows the en-US
changelog and graphics for other languages. Google Play uses the default
language's graphics. A `supply` upload sends release notes only for the
languages that have a `changelogs/<versionCode>.txt`, so the other languages get no
translated "What's new" text.

## Phone screenshots

`fastlane/metadata/android/en-US/images/phoneScreenshots/1.png` to `12.png`
(issue #169) show Home, a session, session notes, History, Stats and the
palette picker, in Hoysala light (1–6) and dark (7–12). F-Droid shows them in
that order for every language. Retake them when one of these screens changes
noticeably:

1. Write a made-up journal: `scripts/screenshot-sample-journal.py
   /tmp/citta_export_sample.json` (fixed seed, nothing personal), and
   `adb push` it to the phone's `Download/`.
2. Clear Citta's data (`adb shell pm clear com.hkadekar.citta`; export first
   if the phone holds a real journal), finish first-run setup in English, and
   import the file from Settings → Import Data.
3. Set the screen to 2:1, which Google Play requires, and turn on demo mode
   for a clean status bar:

   ```sh
   adb shell wm size 1080x2160
   adb shell settings put global sysui_demo_allowed 1
   demo() { adb shell am broadcast -a com.android.systemui.demo -e command "$@"; }
   demo enter
   demo clock -e hhmm 1200
   demo battery -e level 100 -e plugged false
   demo network -e wifi show -e level 4
   demo network -e mobile show -e datatype none -e level 4
   ```

   Pixel phones still show other apps' notification icons in demo mode:
   cover them, or clear the notifications first.
4. Capture each screen with `adb exec-out screencap -p > N.png`, and save
   the final images as 24-bit PNGs without alpha (RGB), which Play requires.
5. Undo everything: `demo exit`,
   `adb shell settings put global sysui_demo_allowed 0`,
   `adb shell wm size reset`, delete the sample file from `Download/`, and
   clear Citta's data again.

`citta/test/platform/fastlane_metadata_test.dart` checks that there are at
least four, numbered 1..n, portrait 24-bit PNGs, within Play's size limits
and at most 2:1.

## Release checklist

Copy this into the release PR description and tick each item.

**Prepare**

- [ ] `master` is green in CI, and every change for this release is merged.
- [ ] Pick the new version `X.Y.Z` (see rule 2), and set `N` to the previous
      release's build number + 1.
- [ ] On a branch `chore/release-vX.Y.Z`, update `version:` in
      `citta/pubspec.yaml` to `X.Y.Z+N`.
- [ ] Check that `targetSdk` in `citta/android/app/build.gradle.kts` still
      meets Google Play's current minimum, which rises every August 31. If
      it doesn't, stop: bump it in its own PR first, following
      [android-target-sdk.md](android-target-sdk.md) (device testing
      included), not in the release's bump commit.
- [ ] Add a row for `vX.Y.Z` to the [release history](#release-history)
      below.
- [ ] Add the store changelog
      `fastlane/metadata/android/en-US/changelogs/<N*10>.txt` (500
      characters at most; `60.txt` for `+6`), and copy it to
      `<N*10+1>.txt`, `<N*10+2>.txt` and `<N*10+3>.txt`, the per-ABI
      versionCodes above. F-Droid and fastlane `supply` (Google Play's app
      bundle has versionCode `N * 10`) show the file for each build's
      versionCode as its "What's new".
      `citta/test/platform/fastlane_metadata_test.dart` fails unless all
      four exist and the three copies match `<N*10>.txt`. (`4.txt` and
      `5.txt` are from before #214, when the versionCode was `N`.)
- [ ] Commit as `chore(release): bump version to X.Y.Z+N`. The bump commit
      changes only these files.
- [ ] Open a PR, wait for CI to pass, and merge it to `master`.

**Tag**

- [ ] Update a local `master` and confirm `HEAD` is the merged bump commit:
      `git pull && git log -1 --oneline`.
- [ ] Run the [release dry run](#release-dry-run) on that commit and wait
      for it to pass:
      `gh workflow run ci.yml --ref master -f ref="$(git rev-parse HEAD)"`,
      then watch that run by its id, as shown there. If it fails, fix the cause in a new PR and start
      again. No version number has been used up yet.
- [ ] Check the version locally before tagging:

      ```sh
      git tag -a vX.Y.Z -m "chore(release): bump version to X.Y.Z+N"
      scripts/check-release-version.sh vX.Y.Z
      ```

      It must print `OK`. If it doesn't, delete the **unpushed** tag
      (`git tag -d vX.Y.Z`), fix the version in a new PR, and start again.
- [ ] Push the tag: `git push origin vX.Y.Z`.

**Publish**

- [ ] Watch the tag's run by its id, not a dry run on the same commit:
      `gh run list --workflow ci.yml --event push --branch vX.Y.Z`, then
      `gh run watch <run-id>`. Its `release` job runs once per ABI. Each leg
      verifies the tag, builds its ABI's APK at F-Droid's build paths and
      checks its privacy manifest and signing key. It then builds the tag
      again, unsigned, and requires `apksigcopier compare` to match the two
      ([fdroid-build.md](fdroid-build.md#reproducible-builds)). Only when
      all three legs pass does the `publish` job create the GitHub Release,
      with `app-armeabi-v7a-release.apk`, `app-arm64-v8a-release.apk`,
      `app-x86_64-release.apk` and `app-debug.apk`. If any comparison fails,
      nothing is published: fix the cause in a new release. The tag stays
      (tags are immutable), so F-Droid's auto-update still tries that
      version and its builds fail, since their `binary:` URLs find no APK.
      That version is skipped on F-Droid; the next release replaces it.
- [ ] Download each `app-<abi>-release.apk` from the release and confirm
      the signer: `scripts/verify-release-key.sh app-arm64-v8a-release.apk`
      (and the other two) prints `OK`
      (see [android-signing-key.md](android-signing-key.md)).
- [ ] Add release notes to the GitHub Release, saying which APK to install
      (`app-arm64-v8a-release.apk` on most phones). Never rename, replace or
      delete its APKs: each F-Droid build entry's `binary:` URL downloads
      one by name and checks its own build against it.
- [ ] **F-Droid** (once Citta is listed): nothing to do for a normal
      release. F-Droid picks up the new tag through auto-update. Check that
      the build shows up on F-Droid within a few days.
      F-Droid builds with the Flutter version `citta/mise.toml` pins at the
      tag, so a Flutter bump needs no fdroiddata change
      ([fdroid-build.md](fdroid-build.md)). If the release changes the
      Android build or `fdroid/metadata/com.hkadekar.citta.yml`, run
      `scripts/fdroid-local-build.sh --ref vX.Y.Z` first to check that
      F-Droid's recipe still builds it (arm64-v8a by default; `--abi` picks
      another).
- [ ] **Google Play** (once Citta is listed): build an app bundle from the tag
      (`flutter build appbundle --release`), upload it to the Play Console,
      and roll it out. To upload the store listing too, use the copy from
      [Store listing translations](#store-listing-translations), never
      `fastlane/metadata/android/` itself.
- [ ] If the release changes what data the app stores or which permissions it
      requests, confirm that [PRIVACY.md](../PRIVACY.md) is still accurate.

## Release history

| Tag | `pubspec.yaml` version | Notes |
| --- | --- | --- |
| `v0.1.0` | `1.0.0+1` | Predates these rules: the tag doesn't match the version, and the check rejects it. Debug-signed, old `com.example.citta` applicationId. |
| `v0.2.0` | `0.2.0+2` | Debug-signed, old applicationId. |
| `v0.2.1` | `0.2.1+3` | Debug-signed, old applicationId. |
| `v0.3.0` | `0.3.0+4` | First release signed with the release key. |
| `v0.4.0` | `0.4.0+5` | First release built reproducibly at F-Droid's build paths; first one submitted to F-Droid. |
| `v0.4.1` | `0.4.1+6` | First release with one APK per ABI (versionCode N*10 + ABI digit). |
| `v0.4.2` | `0.4.2+7` | Fixes from F-Droid testing of v0.4.1, and Save to file for exports. |

The next release's build number is the last row's `N` + 1.
