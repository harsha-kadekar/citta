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
const _utf8Message =
    'android/key.properties is not valid UTF-8; save it as UTF-8';
const _unreadableMessage = "android/key.properties can't be read: ";
const _storeFileMessage = 'android/key.properties storeFile not found: ';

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
        5,
        reason: 'only the read and UTF-8 checks, the field check, the '
            'keystore check (issue #163) and the release-task guard may throw',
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
        expect(signing, contains('signing.getValue("$field")'),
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

  group('reading and resolving key.properties (issue #163)', () {
    late String code;
    late String loader;
    late String resolver;
    late String signing;

    setUpAll(() {
      code = _stripComments(File(_gradlePath).readAsStringSync());
      final load =
          RegExp(r'\bfun loadKeyProperties\(\)[^{]*\{').firstMatch(code);
      loader = load == null ? '' : _blockBody(code, load.end);
      final resolve =
          RegExp(r'\bfun resolveStoreFile\([^)]*\)[^{]*\{').firstMatch(code);
      resolver = resolve == null ? '' : _blockBody(code, resolve.end);
      final release = RegExp(r'\bsigningConfigs\s*\{').firstMatch(code);
      signing = release == null ? '' : _blockBody(code, release.end);
    });

    test('loads keyProperties through loadKeyProperties()', () {
      expect(loader, isNotEmpty,
          reason: 'fun loadKeyProperties() { ... } not found');
      expect(code,
          matches(RegExp(r'val keyProperties\s*=\s*loadKeyProperties\(\)')));
    });

    test('no longer reads key.properties as ISO-8859-1 through a raw stream',
        () {
      // Properties.load(InputStream) decodes ISO-8859-1 and the old
      // FileInputStream was never closed.
      expect(code, isNot(contains('FileInputStream')));
      expect(code, isNot(matches(RegExp(r'load\(\s*keyPropertiesFile'))));
    });

    test('decodes the file as strict UTF-8 and closes the stream', () {
      // newDecoder() reports malformed input instead of replacing it, so a
      // Latin-1 file fails here rather than as a wrong-password error.
      expect(
        loader,
        matches(RegExp(r'keyPropertiesFile\.inputStream\(\)\.use \{\s*'
            r'InputStreamReader\(it, Charsets\.UTF_8\.newDecoder\(\)\)'
            r'\.readText\(\)\s*\}')),
        reason: 'the file must be read inside inputStream().use { }, so the '
            'stream is closed',
      );
      expect(loader, contains('catch (e: CharacterCodingException)'));
    });

    test('fails clearly when key.properties is not valid UTF-8', () {
      expect('throw GradleException('.allMatches(loader).length, 2);
      final match = RegExp(r'throw GradleException\(([\s\S]*?)\n\s*\)')
          .allMatches(loader)
          .where((m) => m.group(1)!.contains(_utf8Message))
          .firstOrNull;
      expect(match, isNotNull);
      final message = match!.group(1)!;
      expect(message, contains(_utf8Message));
      expect(message, contains('android/key.properties.example'));
      expect(message, contains('docs/android-signing-key.md'));
    });

    test('fails clearly when key.properties cannot be read', () {
      // A directory named key.properties, or a file without read
      // permission, must not surface as a raw IOException stack trace.
      final malformed = loader.indexOf('catch (e: CharacterCodingException)');
      final io = loader.indexOf('catch (e: IOException)');
      expect(io, isNonNegative, reason: 'IOException is not caught');
      expect(io, greaterThan(malformed),
          reason: 'CharacterCodingException is an IOException, so it must be '
              'caught first');
      final messages = RegExp(r'throw GradleException\(([\s\S]*?)\n\s*\)')
          .allMatches(loader)
          .map((m) => m.group(1)!)
          .toList();
      expect(
          messages.where((m) => m.contains(_unreadableMessage)), hasLength(1));
      for (final message in messages) {
        expect(message, contains('android/key.properties.example'));
        expect(message, contains('docs/android-signing-key.md'));
      }
    });

    test('strips a leading UTF-8 BOM before parsing', () {
      expect(loader, contains(r'.removePrefix("\uFEFF")'));
      expect(loader, contains('load(StringReader('));
    });

    test('only reads the file when it exists', () {
      expect(loader, contains('keyPropertiesFile.exists()'));
    });

    test('resolveStoreFile trims the path and expands a leading ~/', () {
      expect(resolver, isNotEmpty,
          reason: 'fun resolveStoreFile(...) { ... } not found');
      expect(resolver, contains('.trim()'));
      expect(resolver, contains('startsWith("~/")'));
      // $HOME first, like the shell's ~, so a container or sudo -E with a
      // HOME that differs from the passwd entry still finds the keystore;
      // but only an existing directory, so a Cygwin-style HOME=/home/dev on
      // Windows falls back to user.home.
      expect(
          resolver,
          matches(RegExp(
              r'System\.getenv\("HOME"\)\?\.takeIf \{\s*'
              r'it\.isNotBlank\(\) && File\(it\)\.isDirectory\s*\}'
              r'\s*\?: System\.getProperty\("user\.home"\)')));
    });

    test('resolveStoreFile fails with the resolved path when it is missing',
        () {
      // A missing path, a directory and an unreadable file are each named,
      // so none of them slips through to the signing task.
      expect(resolver, contains('!store.exists() -> "not found"'));
      expect(resolver, contains('!store.isFile -> "is not a file"'));
      expect(resolver, contains('!store.canRead() -> "can\'t be read"'));
      expect('throw GradleException('.allMatches(resolver).length, 1);
      final match = RegExp(r'throw GradleException\(([\s\S]*?)\n\s*\)')
          .firstMatch(resolver);
      expect(match, isNotNull);
      final message = match!.group(1)!;
      expect(message, contains(r'android/key.properties storeFile $problem: '));
      expect(message, contains(r'${store.absolutePath}'));
      expect(message, contains('android/key.properties.example'));
      expect(message, contains('docs/android-signing-key.md'));
    });

    test('the signing config resolves storeFile after the field check', () {
      final required = signing.indexOf('requireKeyProperties()');
      final resolved =
          signing.indexOf('resolveStoreFile(signing.getValue("storeFile"))');
      expect(required, isNonNegative);
      expect(resolved, isNonNegative,
          reason: 'storeFile must go through resolveStoreFile()');
      expect(resolved, greaterThan(required),
          reason: 'missing fields must be reported before the keystore check');
      expect(
        RegExp(r'resolveStoreFile\(').allMatches(code).length,
        2,
        reason: 'resolveStoreFile must only be declared and called once',
      );
    });

    test('uses the passwords and alias exactly as written', () {
      for (final field in ['storePassword', 'keyAlias', 'keyPassword']) {
        expect(
          signing,
          matches(RegExp(r'= signing\.getValue\("' + field + r'"\)\s*\n')),
          reason: '$field must not be trimmed or otherwise changed',
        );
      }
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

    test('describes how key.properties is read and storeFile resolved', () {
      // Issue #163.
      final doc =
          File(_docPath).readAsStringSync().replaceAll(RegExp(r'\s+'), ' ');
      expect(doc, contains(_utf8Message));
      expect(doc, contains(_storeFileMessage.trim()));
      expect(doc, contains('byte order mark'));
      expect(doc, contains('`~/`'));
      expect(doc, contains(r'`~/` uses `$HOME`'));
      expect(doc, contains('exactly as written'));
      expect(doc, contains('android/key.properties storeFile is not a file'));
      expect(doc, contains("android/key.properties storeFile can't be read"));
      expect(doc, contains(r'escape a leading space as `\ `'));
      expect(doc, contains('Only a leading `~/` is expanded'));
      expect(
          doc,
          contains('the CI secrets must not contain a backslash, `\$` or a '
              'backtick, or start with a space'));
      expect(doc, contains(r'write `\\` for a literal backslash'));
    });

    test('key.properties.example notes UTF-8, ~/ and untrimmed passwords',
        () {
      final example = File('android/key.properties.example').readAsStringSync();
      expect(example, contains('UTF-8'));
      expect(example, contains('~/'));
      expect(example, contains('exactly as written'));
      expect(example, contains(r'write \\ for a literal backslash'));
      expect(example, contains(r'escape a leading space as \ '));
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
