# Android target API level

- **Issue:** #124 — Meet Google Play target API level requirement
- **Current values:** `compileSdk = 36`, `targetSdk = 36` (Android 16), pinned
  in `citta/android/app/build.gradle.kts`. `minSdk` (24 in Flutter 3.44.5)
  and `ndkVersion` still come from the Flutter SDK. The NDK has to match
  the Flutter release for reproducible builds. A higher Flutter `minSdk`
  doesn't change runtime behavior, but it drops older devices, so check
  Flutter's release notes for it when bumping the Flutter pin.

## Google Play's requirement

Google Play rejects new apps and app updates whose target API level is below
its current minimum. The minimum rises every year on August 31.

> Starting August 31 2026: New apps and app updates must target Android 16
> (API level 36) or higher to be submitted to Google Play; except for Wear OS
> and Android Automotive OS apps, which must target Android 15 (API level 35)
> or higher, and Android TV and Android XR apps, which must target Android 14
> (API level 34) or higher.

Existing apps that target API 34 or lower stop being offered to new users on
newer Android versions. The optional extension ran to November 1, 2026.

Sources (checked 2026-12-10):

- [Meet Google Play's target API level requirement](https://developer.android.com/google/play/requirements/target-sdk)
  (Android Developers)
- [Target API level requirements for Google Play apps](https://support.google.com/googleplay/android-developer/answer/11926878)
  (Play Console Help)

Citta is a phone and tablet app, so API 36 is the level that applies.

## Why the values are pinned

Flutter 3.44.5 (the version `citta/mise.toml` pins) sets
`flutter.compileSdkVersion` and `flutter.targetSdkVersion` to 36 in
`packages/flutter_tools/gradle/src/main/kotlin/FlutterExtension.kt`, so the
app already targeted 36 before #124. But Flutter raises its default to each
new Android release, and a higher targetSdk turns on new runtime behavior.
Pinning the values means a Flutter upgrade can't change that behavior
without anyone noticing. `citta/test/platform/target_sdk_test.dart` checks
that both are integer literals, that targetSdk is at least Play's minimum,
that compileSdk is at least targetSdk, and that no other Gradle script or
manifest overrides them.

The value is the same 36 Flutter used, so the APK is byte-for-byte what it
was. Reproducible builds (`scripts/fdroid-repro-build.sh`, #111) and
F-Droid's recipe (`fdroid/metadata/com.hkadekar.citta.yml`, #116) don't
read targetSdk and need no change. The build machine needs the
`platforms;android-36` SDK package, as before.

## Bumping targetSdk

Do this before each August 31, when Play's minimum rises:

1. Read the new release's "Behavior changes: apps targeting Android N" page
   and check each change against the list below.
2. Set `compileSdk` and `targetSdk` in `citta/android/app/build.gradle.kts`,
   and update the API level and date in the comment above them.
   compileSdk can be raised on its own, earlier.
3. Raise `_playMinTargetSdk` in `citta/test/platform/target_sdk_test.dart`
   to Play's new minimum, citing the source.
4. Run `scripts/fdroid-local-build.sh` to check that F-Droid's recipe still
   builds, and test on a device running the new Android version (see #126).
5. Update this file.

## Behavior changes at targetSdk 36

These apply because the app targets 35 and 36. They need checking on a
device running Android 15 and Android 16. The pre-release device-testing
matrix is #126.

What the app uses: one activity (`FlutterActivity`) and no notifications.
The app's own manifest declares no permissions, services or receivers. A
debug build's merged manifest (checked with `aapt2 dump`, targetSdk 36)
adds only what plugins and AndroidX bring in: the `ACCESS_NETWORK_STATE`
permission (plus `INTERNET`, which only debug builds declare), the
`share_plus` file provider and receiver, and the AndroidX startup provider
and profile-installer receiver. There is no `<service>` element at all.
Audio is played with `just_audio` and `audio_session` (no `audio_service`,
no Media3, no foreground service). `file_picker` uses the system file
picker (SAF), so it needs no media permissions.

| Change | Applies from | Risk for Citta | What to check |
|---|---|---|---|
| [Audio focus](https://developer.android.com/about/versions/15/behavior-changes-15): an app must be the top app or run a foreground service to request audio focus, otherwise `AUDIOFOCUS_REQUEST_FAILED`. | target 35 | **High.** Citta requests focus (`AndroidAudioFocusGainType.gain`) and has no foreground service. Bells or background music may not start while the screen is locked or another app is in front. Tracked in #179. | Start a session with interval bells and music, lock the screen with the power button, then switch to another app. Do the bells and music still play? |
| [Edge-to-edge](https://developer.android.com/about/versions/15/behavior-changes-15) is enforced, and the opt-out is [gone at 36](https://developer.android.com/about/versions/16/behavior-changes-16). | target 35/36 | **Medium.** Screens whose body is a `SingleChildScrollView` without `SafeArea` (session detail, change password, add quote, enable encryption, stats, history) may put their last content under the 3-button navigation bar. `ListView`s, `SafeArea` screens and the bottom navigation bar handle the insets. Tracked in #180. | With 3-button navigation, scroll each of those screens to the end. Is the last item fully visible and tappable? Is the status bar readable in light and dark themes? |
| [Predictive back](https://developer.android.com/about/versions/16/behavior-changes-16): back animations are on by default, and `onBackPressed` and `KEYCODE_BACK` are no longer delivered. | target 36 | Low. Flutter handles back through `OnBackInvokedCallback`. The recovery-key screen blocks back with `PopScope(canPop: false)`. | On the recovery-key screen, back (gesture and button) must not leave the screen. Back from the home tab goes to the launcher with the back-to-home animation. |
| [Orientation and resizability](https://developer.android.com/about/versions/16/behavior-changes-16) restrictions are ignored on screens 600dp wide or more. | target 36 | Low. Citta locks neither orientation nor resizing. | On a tablet or foldable, rotate during a session and in split screen. Is the layout intact, and does the session state survive? |
| `elegantTextHeight` is ignored. | target 36 | None. It affects Android `TextView`s only, not Flutter's text rendering. | — |
| Foreground service types, notification permission, media permissions, `BOOT_COMPLETED`, local network permission | target 33–36 | None. The app has no foreground service, notifications or media permissions, and no local-network access (only plugins declare `ACCESS_NETWORK_STATE`). | — |
| Sharing files (`share_plus`, through a `FileProvider`) | target 34+ intent rules | Low. | Export a session file and share it to another app. |

Separate from targetSdk, Google Play also requires apps that target Android
15 or higher to support
[16 KB memory page sizes](https://developer.android.com/guide/practices/page-sizes).
The APK's native libraries (the Flutter engine, `libdartjni.so`) haven't
been checked for this yet. Tracked in #181.
