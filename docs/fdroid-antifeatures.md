# F-Droid anti-features review

- **Issue:** #115 — Review F-Droid anti-features for Citta
- **Last reviewed:** 2026-12-07, against master at `52d8fb3` (Citta 0.3.0+4)
- **Anti-feature list:** the ten on
  [f-droid.org/docs/Anti-Features](https://f-droid.org/docs/Anti-Features/)
  that day, plus `NSFW` and `UpstreamNonFree`, which fdroidserver 2.4.6 also
  accepts
- **Builds on:** #102 ([asset licences](../citta/ASSETS_LICENSES.md)) and
  #109 ([dependency audit](fdroid-dependency-audit.md))
- **Used by:** #116 (local F-Droid build) and #117 (fdroiddata merge request)

## Result

**Result:** no anti-features apply.

## Metadata

Citta's F-Droid metadata must declare exactly the anti-features the Result
names, app-wide under `AntiFeatures` or in a build entry, and nothing else.
No fdroiddata metadata file exists yet. Today
`fdroid_antifeatures_test.dart` (described at the end of this page) can
check only the draft recipe in [fdroid-build.md](fdroid-build.md), which
holds just the `Builds` and update fields. Once #116 adds the metadata file
to this repository, the test checks that file as well. #117 must keep the
file it submits to fdroiddata in line with this review.

## Review

| Key | Anti-feature | Verdict | Evidence |
| --- | --- | --- | --- |
| `Ads` | Ads | Does not apply | No ad SDK or ad content. The release build can't reach the network ([PRIVACY.md](../PRIVACY.md), [`privacy_policy_test.dart`](../citta/test/platform/privacy_policy_test.dart)), and no ad SDK is among the dependencies ([dependency audit](fdroid-dependency-audit.md), [`nonfree_dependencies_test.dart`](../citta/test/platform/nonfree_dependencies_test.dart)). |
| `Tracking` | Tracking | Does not apply | No analytics, crash reporting, update checks or other reporting, opt-in or not. The release manifest, including what plugins merge into it, doesn't request `INTERNET` ([`privacy_policy_test.dart`](../citta/test/platform/privacy_policy_test.dart)). `ACCESS_NETWORK_STATE`, added by AndroidX Media3, can't send data and Citta doesn't use it ([PRIVACY.md](../PRIVACY.md)). |
| `NonFreeNet` | Non-Free Network Services | Does not apply | Citta uses no network service. It works offline, without the `INTERNET` permission, and doesn't open links. A Markdown image in a note that points at a URL can't load, since the app can't reach the network ([PRIVACY.md](../PRIVACY.md)). |
| `TetheredNet` | Tethered Network Services | Does not apply | No network service of any kind, so none it depends on ([PRIVACY.md](../PRIVACY.md)). Export and import go through files the user picks and the OS share sheet. |
| `NonFreeDep` | Non-Free Dependencies | Does not apply | No Play Services, Firebase, Play Core or other non-free library, and `fdroid scanner` reports 0 problems for the APK and the source ([dependency audit](fdroid-dependency-audit.md)). Citta needs no other app installed: file picking uses Android's own document picker and sharing uses the system share sheet. |
| `NonFreeAdd` | Non-Free Addons | Does not apply | Citta has no add-ons or plugins and doesn't promote any app or service. |
| `NonFreeAssets` | Non-Free Assets | Does not apply | Every bundled asset has a FOSS licence: the bell sounds are CC0, the quotes are public-domain texts with original MIT translations, and the icon is MIT. No fonts are bundled ([ASSETS_LICENSES.md](../citta/ASSETS_LICENSES.md), [`asset_licenses_test.dart`](../citta/test/assets/asset_licenses_test.dart)). |
| `UpstreamNonFree` | Upstream Non-Free | Does not apply | The Google Play release is built from the same MIT-licensed source and dependencies as the F-Droid one ([LICENSE](../LICENSE), [RELEASING.md](RELEASING.md)). There is no non-free flavour or Play-only code. |
| `KnownVuln` | Known Vulnerability | Does not apply | No known vulnerability in Citta's code or its locked Dart packages ([`pubspec.lock`](../citta/pubspec.lock)): `flutter pub get` reports no pub.dev security advisory for any of them. F-Droid's own check (`fdroid update`, fdroidserver 2.4.6) only flags an outdated OpenSSL `libcrypto`/`libssl` library and the Master Key and Janus APK exploits. Citta bundles neither library (its native libraries are Flutter's and `jni`'s, per the [dependency audit](fdroid-dependency-audit.md)), and a normal Gradle build produces neither exploit. No CVE scan covered the Android (Gradle) libraries, so re-check this for each release. |
| `DisabledAlgorithm` | Signed Using An Unsafe Algorithm | Does not apply | F-Droid signs the APKs it builds with its own key. If #111 ships our own signed APK instead, Citta's key is RSA 2048 with SHA384withRSA ([signing key](android-signing-key.md)), not an outdated algorithm such as MD5 or SHA-1. |
| `NoSourceSince` | Newer Source Not Available | Does not apply | The full source of every release is public on GitHub under MIT ([LICENSE](../LICENSE)), and releases are tagged `vX.Y.Z` ([RELEASING.md](RELEASING.md)). |
| `NSFW` | NSFW | Does not apply | A meditation tracker: session history, bell sounds and scriptural quotes, with no adult content. |

## What would change this

Re-run this review, and update the table and the metadata together, before
merging a change that:

- **adds the `INTERNET` permission or any network call**, such as remote
  quotes, sync, image loading or an update check. Re-check `Ads`,
  `Tracking`, `NonFreeNet` and `TetheredNet`. PRIVACY.md and `privacy_policy_test.dart`
  have to change too, so this can't happen silently.
- **adds a dependency**, especially an analytics, crash-reporting, ads or
  Google Play library. Re-check `NonFreeDep`, `Tracking` and `Ads`.
  `nonfree_dependencies_test.dart` catches the known non-free groups.
- **adds or replaces an asset** (sound, image, font, quote text). Re-check
  `NonFreeAssets`. `asset_licenses_test.dart` requires a licence row.
- **adds Play-only behaviour** (a build flavour, in-app review, billing).
  Re-check `UpstreamNonFree` and `NonFreeDep`.
- **makes F-Droid ship our own signed APK** (#111) or changes the signing
  key. Re-check `DisabledAlgorithm`.

If an anti-feature applies, set its verdict to `Applies` and name it on the
**Result:** paragraph of the Result section. Then declare it in the F-Droid
metadata: app-wide under `AntiFeatures:`, or under a build entry's
`antifeatures:` when it only applies to some versions.

`citta/test/platform/fdroid_antifeatures_test.dart` checks that:

- the table has exactly one row for each anti-feature key F-Droid accepts,
  under F-Droid's name for it;
- the **Result:** paragraph, the only thing in the Result section, matches
  the verdicts. Ignoring case and the final period, it reads exactly "no
  anti-features apply." when none do, and otherwise lists the ones that do
  as code spans in table order: "`` `Tracking` `` applies.", or
  "`` `Ads`, `Tracking` `` and `` `NSFW` `` apply.";
- every repository file this page links to is on disk and tracked by git,
  so the link works on GitHub (stage a newly linked file before running the
  test);
- every F-Droid recipe in the repository declares exactly the anti-features
  marked `Applies`. That means the metadata once #116 adds it
  (`fdroid/metadata/com.hkadekar.citta.yml`,
  `metadata/com.hkadekar.citta.yml` or a `.fdroid.yml`), and every yaml
  block between the `fdroid-recipe` markers in
  [fdroid-build.md](fdroid-build.md) for as long as that page has them.

The test reads this page with a GitHub-flavoured Markdown parser. Keep the
table under `## Review`, every row in the form `` | `Key` | Name | Verdict |
Evidence | `` (a row without a lone `Key` code span in its first cell fails
the test), and the summary as one paragraph starting with **Result:**, alone
under `## Result`. Keep both sections plain Markdown: the test rejects
strikethrough, footnotes, images and raw HTML (comments included) there, so
delete stale text rather than striking or hiding it. When F-Droid adds a
key, add it to the test's `fdroidAntiFeatures` and give it a row here.
