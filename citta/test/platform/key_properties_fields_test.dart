import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Issue #157: when android/key.properties exists but lacks a signing field,
// build.gradle.kts used to fail with a raw Kotlin cast error
// ("null cannot be cast to non-null type kotlin.String") that named neither
// the field nor the docs. The script must read the four fields through a
// helper that reports every missing or blank one in a single GradleException.
// The real builds (missing, blank and complete files) are verified manually
// and recorded in the PR; these tests keep the script and docs in shape.

// `flutter test` runs with citta/ as the working directory.
const _gradlePath = 'android/app/build.gradle.kts';
const _docPath = '../docs/android-signing-key.md';

const _fields = ['storeFile', 'storePassword', 'keyAlias', 'keyPassword'];
const _messagePrefix = 'android/key.properties is missing: ';

void main() {
  group('key.properties field checks in build.gradle.kts', () {
    late String raw;
    late String code;
    late String helper;
    late String signing;

    setUpAll(() {
      raw = File(_gradlePath).readAsStringSync();
      code = _stripComments(raw);
      final header =
          RegExp(r'\bfun requireKeyProperties\(\)[^{]*\{').firstMatch(code);
      helper = header == null ? '' : _blockBody(code, header.end);
      final release = RegExp(r'\bsigningConfigs\s*\{').firstMatch(code);
      signing = release == null ? '' : _blockBody(code, release.end);
    });

    test('no longer casts key.properties values with `as String`', () {
      expect(code, isNot(matches(RegExp(r'keyProperties\[[^\]]*\]\s*as\s'))));
    });

    test('declares the requireKeyProperties helper', () {
      expect(helper, isNotEmpty,
          reason: 'fun requireKeyProperties() { ... } not found');
    });

    test('lists all four signing fields as required', () {
      final list = RegExp(r'val requiredKeyProperties\s*=\s*listOf\(([^)]*)\)')
          .firstMatch(code);
      expect(list, isNotNull, reason: 'requiredKeyProperties list not found');
      final names = RegExp(r'"(\w+)"')
          .allMatches(list!.group(1)!)
          .map((m) => m.group(1))
          .toSet();
      expect(names, _fields.toSet());
    });

    test('treats empty and whitespace-only values as missing', () {
      expect(helper, contains('isNullOrBlank()'));
      expect(helper, isNot(contains('== null')));
    });

    test('reports every missing field in one exception', () {
      // Filtering first, then a single throw with the joined names, reports
      // all missing fields at once; a throw per field would report one per
      // build attempt.
      expect(helper, contains('requiredKeyProperties.filter'));
      expect(helper, contains('missing.joinToString(", ")'));
      expect('throw GradleException('.allMatches(helper).length, 1);
      expect(
        'throw GradleException('.allMatches(code).length,
        2,
        reason: 'only the field check and the release-task guard may throw',
      );
    });

    test('names the missing fields and points at the example and docs', () {
      final match = RegExp(r'throw GradleException\(([\s\S]*?)\n\s*\)')
          .firstMatch(helper);
      expect(match, isNotNull);
      final message = match!.group(1)!;
      expect(message, contains(_messagePrefix));
      expect(message, contains(r'${missing.joinToString(", ")}'));
      expect(message, contains('android/key.properties.example'));
      expect(message, contains('docs/android-signing-key.md'));
    });

    test('the release signing config reads every field through the helper', () {
      expect(signing, isNotEmpty, reason: 'signingConfigs { } not found');
      expect(signing, contains('requireKeyProperties()'));
      for (final field in _fields) {
        expect(signing, contains('.getValue("$field")'),
            reason: '$field must come from requireKeyProperties()');
      }
      expect(signing, isNot(contains('keyProperties[')),
          reason: 'signing fields must not be read from keyProperties '
              'directly');
    });

    test('only checks the fields when key.properties exists', () {
      // An absent file must still reach the release-task guard and its
      // CITTA_ALLOW_UNSIGNED / -PallowUnsignedRelease bypass (issue #112).
      final exists = RegExp(r'if \(keyPropertiesFile\.exists\(\)\) \{')
          .firstMatch(signing);
      expect(exists, isNotNull,
          reason: 'if (keyPropertiesFile.exists()) { } not found in '
              'signingConfigs { }');
      expect(
          _blockBody(signing, exists!.end), contains('requireKeyProperties()'),
          reason: 'the helper must be called inside the exists() check');
      expect(
        RegExp(r'requireKeyProperties\(\)').allMatches(code).length,
        2,
        reason: 'the helper must only be declared and called once, inside '
            'the exists() check',
      );
    });
  });

  group('signing documentation', () {
    test('describes the missing-field error', () {
      final doc =
          File(_docPath).readAsStringSync().replaceAll(RegExp(r'\s+'), ' ');
      expect(doc, contains(_messagePrefix.trim()));
      for (final field in _fields) {
        expect(doc, contains('`$field`'));
      }
    });
  });
}

/// Drops Kotlin comments so a commented-out cast or helper doesn't count.
/// String literals are kept as written, since the message checks need them,
/// and are matched first so a `//` inside one (a URL, say) isn't taken for a
/// comment. Raw `"""` strings, char literals and `${...}` templates that
/// themselves contain a quoted `//` aren't handled; none appear in the
/// script.
String _stripComments(String source) => source.replaceAllMapped(
      RegExp(r'"(?:\\.|[^"\\\n])*"|/\*[\s\S]*?\*/|//[^\n]*'),
      (m) => m[0]!.startsWith('"') ? m[0]! : '',
    );

/// The text between the `{` that ends just before [start] and its matching
/// `}`, or '' if the braces don't balance.
/// Braces inside string literals are counted too, so a string with an
/// unbalanced `{` or `}` would throw it off; the script has none (the
/// message's `${...}` template is balanced).
String _blockBody(String source, int start) {
  var depth = 1;
  for (var i = start; i < source.length; i++) {
    if (source[i] == '{') depth++;
    if (source[i] == '}' && --depth == 0) return source.substring(start, i);
  }
  return '';
}
