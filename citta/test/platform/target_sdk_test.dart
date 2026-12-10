import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Issue #124: Google Play rejects new apps and app updates whose targetSdk is
// below its current minimum. The minimum rises every August 31. Since
// August 31, 2026, phone apps must target Android 16 (API level 36):
//   https://developer.android.com/google/play/requirements/target-sdk
//   https://support.google.com/googleplay/android-developer/answer/11926878
// targetSdk and compileSdk are pinned as literals in build.gradle.kts rather
// than taken from the Flutter SDK, so a Flutter upgrade can't silently change
// the app's runtime behavior. These tests keep the pin in place and at or
// above Play's minimum. See docs/android-target-sdk.md for how to bump it.

/// Google Play's current minimum targetSdk for new phone apps and updates
/// (effective August 31, 2026). Raise it when Play raises the requirement.
const _playMinTargetSdk = 36;

// `flutter test` runs with citta/ as the working directory.
const _gradlePath = 'android/app/build.gradle.kts';

// The other files that could override the app module's SDK levels.
const _otherGradlePaths = [
  'android/build.gradle.kts',
  'android/settings.gradle.kts',
];
const _manifestPaths = [
  'android/app/src/main/AndroidManifest.xml',
  'android/app/src/debug/AndroidManifest.xml',
  'android/app/src/profile/AndroidManifest.xml',
];

void main() {
  group('SDK levels in build.gradle.kts', () {
    late String gradle;
    late String android;
    late String defaultConfig;

    setUpAll(() {
      gradle = _stripCommentsAndStrings(File(_gradlePath).readAsStringSync());
      final header =
          RegExp(r'^android\s*\{', multiLine: true).firstMatch(gradle);
      android = header == null ? '' : _blockBody(gradle, header.end);
      final config = RegExp(r'\bdefaultConfig\s*\{').firstMatch(android);
      defaultConfig = config == null ? '' : _blockBody(android, config.end);
    });

    test('pins targetSdk once, as a literal in defaultConfig { }', () {
      expect(defaultConfig, isNotEmpty,
          reason: 'android { defaultConfig { } } block not found');
      expect(RegExp(r'\btargetSdk\w*\b').allMatches(gradle).length, 1,
          reason: 'targetSdk must be set exactly once, in defaultConfig { }');
      expect(_intAssignment(defaultConfig, 'targetSdk'), isNotNull,
          reason: 'targetSdk must be an integer literal, not '
              'flutter.targetSdkVersion (docs/android-target-sdk.md)');
    });

    test('targets at least Google Play\'s current minimum API level', () {
      final targetSdk = _intAssignment(defaultConfig, 'targetSdk');
      expect(targetSdk, isNotNull);
      expect(targetSdk, greaterThanOrEqualTo(_playMinTargetSdk),
          reason: 'Google Play requires targetSdk >= $_playMinTargetSdk');
    });

    test('pins compileSdk once, as a literal no lower than targetSdk', () {
      expect(RegExp(r'\bcompileSdk\w*\b').allMatches(gradle).length, 1,
          reason: 'compileSdk must be set exactly once, in android { }');
      final compileSdk = _intAssignment(android, 'compileSdk');
      expect(compileSdk, isNotNull,
          reason: 'compileSdk must be an integer literal, not '
              'flutter.compileSdkVersion (docs/android-target-sdk.md)');
      final targetSdk = _intAssignment(defaultConfig, 'targetSdk');
      expect(targetSdk, isNotNull);
      expect(compileSdk, greaterThanOrEqualTo(targetSdk!));
    });

    test('no other Gradle script or manifest overrides the SDK levels', () {
      final sdkSetting = RegExp(r'\b(targetSdk|compileSdk)\w*\b');
      for (final path in _otherGradlePaths) {
        final other = _stripCommentsAndStrings(File(path).readAsStringSync());
        expect(other, isNot(matches(sdkSetting)),
            reason: '$path must not override the app module\'s SDK levels');
      }
      for (final path in _manifestPaths) {
        final file = File(path);
        if (!file.existsSync()) continue;
        final manifest = file
            .readAsStringSync()
            .replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');
        expect(manifest, isNot(matches(RegExp(r'<uses-sdk\b|targetSdkVersion'))),
            reason: '$path must not declare <uses-sdk> or targetSdkVersion');
      }
    });
  });
}

/// The integer literal assigned to [name] directly in [block] (for example
/// `targetSdk = 36`), or null if it is assigned anything else or not at all.
int? _intAssignment(String block, String name) {
  final match = RegExp('\\b$name\\s*=\\s*(\\d+)\\s*(?:\\n|;|\$)')
      .firstMatch(block);
  return match == null ? null : int.parse(match[1]!);
}

/// Drops Kotlin comments and blanks string literals, so a commented-out
/// setting doesn't count. Not a full Kotlin lexer: nested block comments, raw
/// `"""` strings and char literals aren't handled, and none appear in these
/// scripts. A string template that nests quotes (`"${f(", ")}"`) works only
/// while its inner strings hold no `//`.
String _stripCommentsAndStrings(String source) => source.replaceAllMapped(
      RegExp(r'"(?:\\.|[^"\\\n])*"|/\*[\s\S]*?\*/|//[^\n]*'),
      (m) => m[0]!.startsWith('"') ? '""' : '',
    );

/// The text between the `{` that ends just before [start] and its matching
/// `}`, or '' if the braces don't balance.
String _blockBody(String source, int start) {
  var depth = 1;
  for (var i = start; i < source.length; i++) {
    if (source[i] == '{') depth++;
    if (source[i] == '}' && --depth == 0) return source.substring(start, i);
  }
  return '';
}
