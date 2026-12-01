import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Issue #112: F-Droid's build server runs `flutter build apk --release`
// without a keystore. The release-signing guard in build.gradle.kts must stay
// loud by default but be bypassable, and the bypass must be documented for
// the F-Droid recipe. The real builds (with and without the bypass) are
// verified manually and recorded in the PR; these tests keep the script and
// docs from drifting apart.

// `flutter test` runs with citta/ as the working directory.
const _gradlePath = 'android/app/build.gradle.kts';
const _docPath = '../docs/android-signing-key.md';

const _gradleProperty = 'allowUnsignedRelease';
const _envVar = 'CITTA_ALLOW_UNSIGNED';

void main() {
  group('release signing guard in build.gradle.kts', () {
    late String gradle;
    // The release-task guard, from `tasks.configureEach` to the end. The
    // key.properties field check (issue #157) throws its own GradleException
    // earlier in the script, so the guard checks below are scoped to this.
    late String guard;

    setUpAll(() {
      gradle = File(_gradlePath).readAsStringSync();
      final start = RegExp(r'^tasks\.configureEach\s*\{', multiLine: true)
          .firstMatch(gradle);
      guard = start == null ? '' : gradle.substring(start.start);
    });

    test('reads the allowUnsignedRelease Gradle property', () {
      expect(gradle, contains('findProperty("$_gradleProperty")'));
    });

    test('reads the CITTA_ALLOW_UNSIGNED environment variable', () {
      expect(gradle, contains('System.getenv("$_envVar")'));
    });

    test('guards both assemble and bundle release tasks', () {
      expect(
        gradle,
        contains('(name.startsWith("assemble") || name.startsWith("bundle")) '
            '&& name.contains("Release")'),
      );
    });

    test('throws only inside the bypass-aware check', () {
      // The throw must sit directly inside the guarded `if`, so moving it
      // out (always failing) or dropping the bypass breaks this test.
      expect(guard, isNotEmpty, reason: 'tasks.configureEach not found');
      expect(
        guard,
        matches(RegExp(
            r'if \(!keyPropertiesFile\.exists\(\) && !allowUnsignedRelease\) \{'
            r'\s*throw GradleException\(')),
      );
      expect('throw GradleException('.allMatches(guard).length, 1);
    });

    test('still fails loudly, naming key.properties and the bypass', () {
      // The message ends at the call's closing paren on its own line.
      expect(guard, isNotEmpty, reason: 'tasks.configureEach not found');
      final match =
          RegExp(r'throw GradleException\(([\s\S]*?)\n\s*\)').firstMatch(guard);
      expect(match, isNotNull);
      final message = match!.group(1)!;
      expect(message, contains('key.properties'));
      expect(message, contains('$_envVar=1'));
      expect(message, contains('-P$_gradleProperty'));
    });

    test('only accepts explicit true values for the bypass', () {
      // CITTA_ALLOW_UNSIGNED=0 or =false must not open the bypass.
      expect(gradle, contains('in setOf("1", "true")'));
      expect(gradle, contains('isTruthy(System.getenv("$_envVar"))'));
      expect(
        RegExp(r'System\.getenv\("' '$_envVar' r'"\)')
            .allMatches(gradle)
            .length,
        1,
        reason: 'the env var must only be read through isTruthy',
      );
    });

    test('treats the bare -PallowUnsignedRelease flag as on', () {
      // Gradle sets a value-less -P property to "", which must count as on;
      // -PallowUnsignedRelease=false, =0 or a whitespace-only value must
      // still keep the guard.
      expect(gradle, contains('it.toString().isEmpty() || isTruthy(it)'));
      final bypass = RegExp(r'val allowUnsignedRelease =[\s\S]*?\n\n')
          .firstMatch(gradle)!
          .group(0)!;
      expect(bypass, isNot(contains('isBlank()')));
    });

    test('with no key.properties, nothing fails before the guard', () {
      // Issue #163: the UTF-8 check and the keystore check must only run
      // when android/key.properties exists, so a build without it still
      // reaches the guard above and its bypass.
      final load = RegExp(r'\bfun loadKeyProperties\(\)[^{]*\{')
          .firstMatch(gradle);
      expect(load, isNotNull, reason: 'fun loadKeyProperties() not found');
      expect(
        gradle.substring(load!.end),
        matches(RegExp(r'^\s*if \(!keyPropertiesFile\.exists\(\)\) '
            r'return Properties\(\)')),
        reason: 'loadKeyProperties() must return early with no file',
      );
      final signing = RegExp(
        r'signingConfigs \{\s*if \(keyPropertiesFile\.exists\(\)\) \{'
        r'[^}]*resolveStoreFile\(',
      );
      expect(gradle, matches(signing),
          reason: 'resolveStoreFile() must run inside the exists() check');
    });

    test('android/gradle.properties never sets the bypass', () {
      final props = File('android/gradle.properties').readAsStringSync();
      expect(props, isNot(contains(_gradleProperty)));
    });
  });

  group('F-Droid documentation', () {
    late String doc;

    setUpAll(() => doc = File(_docPath).readAsStringSync());

    test('documents the CITTA_ALLOW_UNSIGNED=1 bypass for the recipe', () {
      final fdroid = doc.indexOf('### F-Droid');
      expect(fdroid, isNonNegative);
      final section = doc.substring(fdroid);
      expect(section, contains('$_envVar=1'));
      expect(section, contains('flutter build apk --release'));
    });

    test('documents the -PallowUnsignedRelease Gradle property', () {
      expect(doc, contains('-P$_gradleProperty'));
      expect(doc, contains('flutter build apk --release -P$_gradleProperty'));
    });

    test('warns that the unsigned APK must never be published', () {
      final flat = doc.replaceAll(RegExp(r'\s+'), ' ');
      expect(flat, contains('must never be published'));
      expect(
          flat,
          contains(
              'unsigned `build/app/outputs/bundle/release/app-release.aab`'));
    });

    test('warns against setting the bypass in gradle.properties', () {
      // Collapse line wrapping so re-flowing the paragraph doesn't matter.
      final section = doc
          .substring(doc.indexOf('### F-Droid'))
          .replaceAll(RegExp(r'\s+'), ' ');
      expect(
        section,
        contains('Never put `$_gradleProperty` in a `gradle.properties` file'),
      );
    });
  });
}
