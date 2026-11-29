import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Issue #108: AGP embeds an dependency-metadata blob, encrypted with a Google
// key, in release APKs (the DEPENDENCY_INFO_BLOCK, ID 0x504b4453, in
// the APK Signing Block) and AABs. F-Droid flags it as non-free, so
// build.gradle.kts must turn it off for both. The real builds are inspected
// manually and recorded in the PR; these tests keep the setting from being
// dropped, moved out of android { } or flipped back on.

// `flutter test` runs with citta/ as the working directory.
const _gradlePath = 'android/app/build.gradle.kts';

// The other Gradle scripts that could reconfigure the app module.
const _otherGradlePaths = [
  'android/build.gradle.kts',
  'android/settings.gradle.kts',
];

void main() {
  group('dependenciesInfo in build.gradle.kts', () {
    late String gradle;
    late String android;
    late String block;

    setUpAll(() {
      gradle = _stripCommentsAndStrings(File(_gradlePath).readAsStringSync());
      final header =
          RegExp(r'^android\s*\{', multiLine: true).firstMatch(gradle);
      android = header == null ? '' : _blockBody(gradle, header.end);
      final info = RegExp(r'\bdependenciesInfo\s*\{').firstMatch(android);
      block = info == null ? '' : _blockBody(android, info.end);
    });

    test('declares a dependenciesInfo block inside android { }', () {
      expect(android, isNotEmpty, reason: 'android { } block not found');
      expect(android, matches(RegExp(r'\bdependenciesInfo\s*\{')));
      expect(
        RegExp(r'\bdependenciesInfo\b').allMatches(gradle).length,
        1,
        reason: 'dependenciesInfo must only be configured inside android { }',
      );
    });

    test('keeps the dependency-info blob out of the APK', () {
      expect(block, matches(RegExp(r'\bincludeInApk\s*=\s*false\b')),
          reason: 'dependenciesInfo { } must set includeInApk = false');
    });

    test('keeps the dependency-info blob out of the bundle', () {
      expect(block, matches(RegExp(r'\bincludeInBundle\s*=\s*false\b')),
          reason: 'dependenciesInfo { } must set includeInBundle = false');
    });

    test('never turns either flag back on', () {
      // Every mention of either flag must be the `= false` assignment in the
      // block, so `= true`, `.set(true)` or a second assignment elsewhere
      // all fail.
      for (final flag in ['includeInApk', 'includeInBundle']) {
        final mentions = RegExp('\\b$flag\\b').allMatches(gradle).length;
        final falseAssignments =
            RegExp('\\b$flag\\s*=\\s*false\\b').allMatches(gradle).length;
        expect(mentions, 1, reason: '$flag must be set exactly once');
        expect(falseAssignments, 1, reason: '$flag must be set to false');
      }
    });

    test('no other Gradle script touches dependenciesInfo', () {
      for (final path in _otherGradlePaths) {
        final other = _stripCommentsAndStrings(File(path).readAsStringSync());
        expect(
          other,
          isNot(matches(
              RegExp(r'\b(dependenciesInfo|includeInApk|includeInBundle)\b'))),
          reason: '$path must not override the app module\'s dependenciesInfo',
        );
      }
    });
  });
}

/// Drops Kotlin comments and blanks string literals, so a commented-out
/// block doesn't count as configured, a comment naming a flag doesn't count
/// as a use, and a `//` or brace inside a string can't confuse the parsing.
/// It's not a full Kotlin lexer: nested block comments, raw `"""` strings
/// and char literals aren't handled. None of them appear in these scripts.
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
