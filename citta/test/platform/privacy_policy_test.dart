import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Issue #106: Citta publishes a privacy policy (required by Google Play,
// expected by F-Droid users) at a stable public URL linked from the README.
// The policy's central claim is that the app makes no network requests, so
// the release (main) manifest must never request the INTERNET permission —
// adding it without revising PRIVACY.md would make the policy false.
const _mainManifest = 'android/app/src/main/AndroidManifest.xml';

/// Where Gradle writes the release manifest after merging in every
/// plugin/library manifest — the permissions the shipped APK actually
/// requests. Only present after `flutter build apk --release`; CI's release
/// job builds it and then re-runs this test, so a dependency that adds
/// INTERNET via manifest merging blocks the release even though
/// [_mainManifest] is clean.
const _mergedReleaseManifestDir =
    'build/app/intermediates/merged_manifests/release/processReleaseManifest';

/// The merged release manifests under [dir]: `AndroidManifest.xml` of a
/// universal build, and `<abi>/AndroidManifest.xml` of each ABI of a split
/// build (issue #214).
List<File> mergedReleaseManifests(String dir) {
  final root = Directory(dir);
  if (!root.existsSync()) return const [];
  return [
    File('$dir/AndroidManifest.xml'),
    for (final sub in root.listSync().whereType<Directory>())
      File('${sub.path}/AndroidManifest.xml'),
  ].where((f) => f.existsSync()).toList();
}
const _internet = 'android.permission.INTERNET';
const _policyReason = 'PRIVACY.md states Citta cannot connect to the '
    'internet; update the policy before adding network access';
const _privacyPolicy = '../PRIVACY.md';
const _readme = '../README.md';
const _publicUrl =
    'https://github.com/harsha-kadekar/citta/blob/master/PRIVACY.md';

/// Returns the `android:name` of every `<uses-permission>` element in a
/// manifest [source], ignoring XML comments and attribute order.
List<String> requestedPermissions(String source) {
  final uncommented = source.replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');
  return RegExp(r'<uses-permission\b[^>]*>', dotAll: true)
      .allMatches(uncommented)
      .map((m) => RegExp(r'android:name\s*=\s*"([^"]*)"')
          .firstMatch(m.group(0)!)
          ?.group(1))
      .whereType<String>()
      .toList();
}

void main() {
  // Issue #214: a split build (`--split-per-abi`) merges one manifest per
  // ABI, under <dir>/<abi>/AndroidManifest.xml; a universal build writes
  // <dir>/AndroidManifest.xml. The release job builds one ABI per leg.
  group('mergedReleaseManifests', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('citta_manifests_'));
    tearDown(() => dir.deleteSync(recursive: true));

    File write(String path) =>
        File('${dir.path}/$path')..createSync(recursive: true);

    test('finds a universal build\'s manifest', () {
      write('AndroidManifest.xml');
      expect(mergedReleaseManifests(dir.path).map((f) => f.path),
          ['${dir.path}/AndroidManifest.xml']);
    });

    test('finds every ABI\'s manifest of a split build', () {
      write('armeabi-v7a/AndroidManifest.xml');
      write('x86_64/AndroidManifest.xml');
      write('x86_64/notes.txt');
      expect(mergedReleaseManifests(dir.path).map((f) => f.path).toList()..sort(), [
        '${dir.path}/armeabi-v7a/AndroidManifest.xml',
        '${dir.path}/x86_64/AndroidManifest.xml',
      ]);
    });

    test('finds nothing without a release build', () {
      expect(mergedReleaseManifests('${dir.path}/missing'), isEmpty);
    });
  });

  group('requestedPermissions', () {
    test('reads names regardless of attribute order', () {
      const source = '<manifest>'
          '<uses-permission android:maxSdkVersion="28"\n'
          '    android:name="android.permission.INTERNET"/>'
          '</manifest>';
      expect(requestedPermissions(source), ['android.permission.INTERNET']);
    });

    test('ignores permissions inside XML comments', () {
      const source = '<manifest><!-- <uses-permission '
          'android:name="android.permission.INTERNET"/> --></manifest>';
      expect(requestedPermissions(source), isEmpty);
    });
  });

  group('privacy policy', () {
    test('release manifest does not request the INTERNET permission', () {
      expect(
        requestedPermissions(File(_mainManifest).readAsStringSync()),
        isNot(contains(_internet)),
        reason: _policyReason,
      );
    });

    test(
      'merged release manifest does not request the INTERNET permission',
      () {
        final manifests = mergedReleaseManifests(_mergedReleaseManifestDir);
        expect(manifests, isNotEmpty,
            reason: 'no merged release manifest under '
                '$_mergedReleaseManifestDir');
        for (final manifest in manifests) {
          expect(
            requestedPermissions(manifest.readAsStringSync()),
            isNot(contains(_internet)),
            reason: '${manifest.path}: $_policyReason (a dependency may have '
                'added it via manifest merging)',
          );
        }
      },
      // CI's release job sets CITTA_REQUIRE_RELEASE_MANIFEST=1, so a
      // manifest missing there fails instead of skipping (issue #111).
      skip: mergedReleaseManifests(_mergedReleaseManifestDir).isNotEmpty ||
              Platform.environment['CITTA_REQUIRE_RELEASE_MANIFEST'] == '1'
          ? false
          : 'no release build; run `flutter build apk --release` first',
    );

    test('PRIVACY.md exists at the repository root', () {
      final policy = File(_privacyPolicy);
      expect(policy.existsSync(), isTrue);
      expect(policy.readAsStringSync().trim(), isNotEmpty);
    });

    test('README links to the policy and its public URL', () {
      final readme = File(_readme).readAsStringSync();
      expect(readme, contains('](PRIVACY.md)'));
      expect(readme, contains(_publicUrl));
    });
  });
}
