import 'dart:io';
import 'dart:typed_data';

import 'package:citta/l10n/app_localizations.dart';
import 'package:citta/services/audio_service.dart';
import 'package:citta/theme/app_palette.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fdroid_metadata_test.dart' show splitAbis;

// Issue #113: F-Droid (and fastlane `supply` for Google Play) read the store
// listing from `fastlane/metadata/android/<locale>/` at the repo root. These
// tests keep the en-US listing within the stores' limits and make every
// version bump ship a changelog for its versionCode.
//
// Issue #114: every other supported app locale has a translated listing too.

// `flutter test` runs with citta/ as the working directory; fastlane/ and
// docs/ live at the repo root.
const _metadataRoot = '../fastlane/metadata/android';
const _enUs = '$_metadataRoot/en-US';
const _pubspec = 'pubspec.yaml';
const _releasingDoc = '../docs/RELEASING.md';

/// The listing directory of each supported app locale other than English.
/// Where Google Play supports the language, the directory uses Play's code
/// (so a fastlane `supply` upload accepts it, e.g. `de-DE`). Hebrew is the
/// exception: it uses `he`, the code F-Droid apps use, and the Play upload in
/// docs/RELEASING.md renames it to Play's `iw-IL`. Play has no listing
/// language for as, kok, mai, or, sa and tcy, so those use the plain app code
/// and only F-Droid shows them.
const listingLocales = {
  'ar': 'ar', 'as': 'as', 'bn': 'bn-BD', 'de': 'de-DE', 'es': 'es-ES', //
  'fr': 'fr-FR', 'gu': 'gu', 'he': 'he', 'hi': 'hi-IN', 'it': 'it-IT',
  'ja': 'ja-JP', 'kn': 'kn-IN', 'kok': 'kok', 'mai': 'mai', 'ml': 'ml-IN',
  'mr': 'mr-IN', 'or': 'or', 'pa': 'pa', 'pt': 'pt-BR', 'ru': 'ru-RU',
  'sa': 'sa', 'ta': 'ta-IN', 'tcy': 'tcy', 'te': 'te-IN', 'ur': 'ur',
  'zh': 'zh-CN',
};

/// The Play upload step in docs/RELEASING.md that gives the Hebrew listing
/// Play's code.
const _playHebrewRename = r'mv "$meta"/he "$meta"/iw-IL';

/// The listing directories Google Play has no listing language for. They
/// use the plain app code, and docs/RELEASING.md's Play upload removes them.
const playUnsupportedListings = {'as', 'kok', 'mai', 'or', 'sa', 'tcy'};

/// The app locales written in the Latin script, which get a vocabulary
/// check instead of [_localeScripts]' script check.
const _latinScriptLocales = {'de', 'es', 'fr', 'it', 'pt'};

/// The script a translated listing for each non-Latin-script app locale is
/// written in, as a character class of that script's Unicode blocks.
const _localeScripts = {
  'ar': r'\u0600-\u06FF', 'ur': r'\u0600-\u06FF', //
  'as': r'\u0980-\u09FF', 'bn': r'\u0980-\u09FF',
  'hi': r'\u0900-\u097F', 'kok': r'\u0900-\u097F', 'mai': r'\u0900-\u097F',
  'mr': r'\u0900-\u097F', 'sa': r'\u0900-\u097F',
  'gu': r'\u0A80-\u0AFF', 'pa': r'\u0A00-\u0A7F', 'or': r'\u0B00-\u0B7F',
  'ta': r'\u0B80-\u0BFF', 'te': r'\u0C00-\u0C7F', 'kn': r'\u0C80-\u0CFF',
  'tcy': r'\u0C80-\u0CFF', 'ml': r'\u0D00-\u0D7F',
  'he': r'\u0590-\u05FF', 'ru': r'\u0400-\u04FF',
  'ja': r'\u3040-\u30FF\u4E00-\u9FFF', 'zh': r'\u4E00-\u9FFF',
};

/// Code points of the digit zero in the native digit sets the translated
/// listings may use (Arabic-Indic, Extended Arabic-Indic, Devanagari,
/// Bengali, Gurmukhi, Gujarati, Odia, Tamil, Telugu, Kannada, Malayalam and
/// fullwidth).
const _nativeDigitZeros = [
  0x0660, 0x06F0, 0x0966, 0x09E6, 0x0A66, 0x0AE6, 0x0B66, 0x0BE6, 0x0C66, //
  0x0CE6, 0x0D66, 0xFF10,
];

/// [text] with every native digit replaced by its ASCII digit.
String asciiDigits(String text) => String.fromCharCodes(text.runes.map((r) {
      for (final zero in _nativeDigitZeros) {
        if (r >= zero && r <= zero + 9) return 0x30 + r - zero;
      }
      return r;
    }));

/// The whole numbers in [text], in order, after [asciiDigits].
List<int> numbersIn(String text) => RegExp(r'\d+')
    .allMatches(asciiDigits(text))
    .map((m) => int.parse(m.group(0)!))
    .toList();

/// Whether [summary] uses sentence punctuation from a non-Latin script,
/// which `fdroid lint`'s ASCII-only punctuation rule doesn't see.
bool hasNonLatinSentencePunctuation(String summary) =>
    RegExp('[\u0964\u0965\u3002\uFF0E\uFF01\uFF1F\u06D4\u061F]')
        .hasMatch(summary) ||
    RegExp(r'[\p{L}\p{M}\p{N}][.!?](\s|$)', unicode: true)
        .hasMatch(summary) ||
    RegExp(r'[.!?]$').hasMatch(summary.trim());

/// The share of [text]'s letters that fall in the character class [script].
double scriptShare(String text, String script) {
  final letters = RegExp(r'\p{L}', unicode: true).allMatches(text).length;
  if (letters == 0) return 0;
  final inScript = RegExp('(?=\\p{L})[$script]', unicode: true);
  return inScript.allMatches(text).length / letters;
}

/// The share of [text]'s words (4 or more letters, case ignored) that also
/// occur in [english]. A real translation shares little more than names
/// and technical terms; a lightly edited English copy shares most words.
double englishWordShare(String text, String english) {
  final word = RegExp(r'\p{L}{4,}', unicode: true);
  Iterable<String> wordsOf(String t) =>
      word.allMatches(t).map((m) => m.group(0)!.toLowerCase());
  final englishWords = wordsOf(english).toSet();
  final words = wordsOf(text).toList();
  if (words.isEmpty) return 0;
  return words.where(englishWords.contains).length / words.length;
}

/// Tags F-Droid's description renderer prohibits.
const _prohibitedTags = [
  'applet', 'base', 'body', 'button', 'embed', 'form', 'head', 'html', //
  'iframe', 'img', 'input', 'link', 'object', 'picture', 'script', 'source',
  'style', 'svg', 'video',
];

/// Reads a listing text file, failing with a clear message if it's missing.
String _readText(String relativePath, {String dir = _enUs}) {
  final file = File('$dir/$relativePath');
  expect(file.existsSync(), isTrue, reason: '${file.path} is missing');
  return file.readAsStringSync();
}

/// The number of characters a store counts: Unicode code points, without the
/// file's trailing newline.
int _storeLength(String text) => text.trimRight().runes.length;

/// The `+N` build number (Android versionCode) of `version:` in [pubspec].
int versionCodeOf(String pubspec) {
  final match = RegExp(
          r'''^version:\s*(["']?)\d+\.\d+\.\d+\+([1-9]\d*)\1\s*(#.*)?$''',
          multiLine: true)
      .firstMatch(pubspec);
  if (match == null) {
    throw const FormatException('no +N build number in pubspec');
  }
  return int.parse(match.group(2)!);
}

/// The problems `fdroid lint` (fdroidserver 2.4) reports for an app
/// [summary], which F-Droid takes from short_description.txt.
List<String> summaryLintProblems(String summary) => [
      if (RegExp(r'\b(free software|open source)\b', caseSensitive: false)
          .hasMatch(summary))
        'No need to specify that the app is Free Software',
      if (RegExp(
              r'((your|for).*android|android.*(app|device|client|port|version))',
              caseSensitive: false)
          .hasMatch(summary))
        'No need to specify that the app is for Android',
      if (RegExp(r'[a-z0-9][.!?]( |$)').hasMatch(summary))
        'Punctuation should be avoided',
      if (summary != summary.trim()) 'Unnecessary leading or trailing space',
    ];

/// Width and height from a PNG's IHDR chunk, or null if [bytes] isn't a PNG.
(int, int)? pngSize(Uint8List bytes) {
  const signature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  if (bytes.length < 24) return null;
  for (var i = 0; i < signature.length; i++) {
    if (bytes[i] != signature[i]) return null;
  }
  if (String.fromCharCodes(bytes.sublist(12, 16)) != 'IHDR') return null;
  final data = ByteData.sublistView(bytes);
  return (data.getUint32(16), data.getUint32(20));
}

/// The IHDR color type of a PNG (6 = truecolor with alpha), or null if
/// [bytes] isn't a PNG.
int? pngColorType(Uint8List bytes) =>
    bytes.length > 25 && pngSize(bytes) != null ? bytes[25] : null;

/// The IHDR bit depth per channel of a PNG, or null if [bytes] isn't a PNG.
int? pngBitDepth(Uint8List bytes) =>
    bytes.length > 25 && pngSize(bytes) != null ? bytes[24] : null;

/// Whether [text] ends with a blank or whitespace-only line, with LF or CRLF
/// line endings.
bool hasTrailingBlankLine(String text) => RegExp(r'\n\s*\n\s*$').hasMatch(text);

/// Checks [text] against a store field's rules: non-empty, at most [maxLength]
/// characters, no blank lines at either end, no trailing whitespace on any
/// line, no prohibited HTML tags and, if [singleLine], no line breaks.
void _expectListingText(String name, String text, int maxLength,
    {bool singleLine = false}) {
  final trimmed = text.trim();
  expect(trimmed, isNotEmpty, reason: '$name is empty');
  expect(_storeLength(text), lessThanOrEqualTo(maxLength),
      reason: '$name is over the $maxLength-character limit');
  expect(text.trimLeft(), text, reason: '$name starts with whitespace');
  expect(hasTrailingBlankLine(text), isFalse,
      reason: '$name ends with a blank line');
  final content = text.replaceFirst(RegExp(r'\r?\n$'), '');
  final lines = content.split(RegExp(r'\r?\n'));
  for (final line in lines) {
    expect(line.trimRight(), line,
        reason: '$name has trailing whitespace on a line');
  }
  if (singleLine) {
    expect(lines, hasLength(1), reason: '$name must be a single line');
  }
  for (final tag in _prohibitedTags) {
    expect(RegExp('<\\s*/?\\s*$tag\\b', caseSensitive: false).hasMatch(text),
        isFalse,
        reason: '$name uses <$tag>, which F-Droid prohibits');
  }
}

void main() {
  group('helpers', () {
    test('versionCodeOf reads the +N build number', () {
      expect(versionCodeOf('name: citta\nversion: 0.3.0+4\n'), 4);
      // scripts/check-release-version.sh accepts quotes; so must this.
      expect(versionCodeOf('version: "0.4.0+5"\n'), 5);
      expect(versionCodeOf("version: '0.4.0+6'\n"), 6);
      expect(versionCodeOf('version: 0.4.0+7 # next release\n'), 7);
      expect(() => versionCodeOf('version: 0.3.0\n'), throwsFormatException);
      // Like scripts/check-release-version.sh: no padded or zero build number.
      expect(() => versionCodeOf('version: 0.4.0+05\n'), throwsFormatException);
      expect(() => versionCodeOf('version: 0.4.0+0\n'), throwsFormatException);
      expect(() => versionCodeOf('version: 0.4+5\n'), throwsFormatException);
      expect(
          () => versionCodeOf('version: "0.4.0+5\'\n'), throwsFormatException);
    });

    test('summaryLintProblems mirrors fdroid lint', () {
      expect(summaryLintProblems('Offline meditation timer'), isEmpty);
      expect(summaryLintProblems('A timer. No ads'),
          contains('Punctuation should be avoided'));
      expect(summaryLintProblems('Timer and journal.'),
          contains('Punctuation should be avoided'));
      expect(summaryLintProblems('An open source timer'),
          contains('No need to specify that the app is Free Software'));
      expect(summaryLintProblems('A timer app for Android'),
          contains('No need to specify that the app is for Android'));
    });

    test('hasTrailingBlankLine catches LF, CRLF and whitespace-only lines', () {
      expect(hasTrailingBlankLine('text\n'), isFalse);
      expect(hasTrailingBlankLine('text\r\n'), isFalse);
      expect(hasTrailingBlankLine('text\n\n'), isTrue);
      expect(hasTrailingBlankLine('text\r\n\r\n'), isTrue);
      expect(hasTrailingBlankLine('text\n \n'), isTrue);
    });

    test('asciiDigits and numbersIn read native digits', () {
      expect(asciiDigits('११ ১১ ١١ ۱۱ ௧௧ ೧೧ abc'), '11 11 11 11 11 11 abc');
      expect(numbersIn('AES-256 and ७ palettes in २७ languages'), [256, 7, 27]);
    });

    test('hasNonLatinSentencePunctuation catches danda, 。 and ۔', () {
      expect(hasNonLatinSentencePunctuation('ध्यान टाइमर'), isFalse);
      expect(hasNonLatinSentencePunctuation('ध्यान टाइमर।'), isTrue);
      expect(hasNonLatinSentencePunctuation('冥想计时器。无广告'), isTrue);
      expect(hasNonLatinSentencePunctuation('مراقبہ ٹائمر۔'), isTrue);
      expect(hasNonLatinSentencePunctuation('Таймер медитации.'), isTrue);
      expect(
          hasNonLatinSentencePunctuation('Таймер медитации. Без рекламы'),
          isTrue);
      expect(hasNonLatinSentencePunctuation('डायरी. बिना विज्ञापन'), isTrue,
          reason: 'ी is a combining mark, not a letter');
      expect(hasNonLatinSentencePunctuation('AES-256-GCM, Argon2id'), isFalse);
    });

    test('scriptShare measures the letters in a script', () {
      expect(scriptShare('ध्यान', r'\u0900-\u097F'), 1.0);
      expect(scriptShare('Meditation timer', r'\u0900-\u097F'), 0.0);
      expect(scriptShare('', r'\u0900-\u097F'), 0.0);
    });

    test('englishWordShare flags a lightly edited English copy', () {
      const english = 'Write notes after each session, with formatting';
      expect(englishWordShare('Write notes: after each session', english), 1.0);
      expect(englishWordShare('Scrivi note dopo ogni seduta', english),
          lessThan(0.4));
      expect(englishWordShare('', english), 0.0);
    });

    test('pngSize reads IHDR and rejects non-PNG bytes', () {
      final png = Uint8List(24)
        ..setAll(0, [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
        ..setAll(12, 'IHDR'.codeUnits);
      ByteData.sublistView(png)
        ..setUint32(16, 1024)
        ..setUint32(20, 500);
      expect(pngSize(png), (1024, 500));
      expect(pngColorType(png), isNull, reason: 'too short to hold color type');
      final rgba = Uint8List(26)
        ..setAll(0, png)
        ..[24] = 8
        ..[25] = 6;
      expect(pngColorType(rgba), 6);
      expect(pngBitDepth(rgba), 8);
      expect(pngSize(Uint8List.fromList('not a png at all, really'.codeUnits)),
          isNull);
    });
  });

  group('fastlane en-US listing', () {
    test('lives at the repo root, where F-Droid and supply look for it', () {
      expect(Directory(_enUs).existsSync(), isTrue,
          reason: 'expected the listing at fastlane/metadata/android/en-US/');
    });

    // F-Droid allows 50 characters, Google Play's app name only 30.
    test('title.txt is at most 30 characters', () {
      _expectListingText('title.txt', _readText('title.txt'), 30,
          singleLine: true);
    });

    test('short_description.txt is at most 80 characters', () {
      _expectListingText(
          'short_description.txt', _readText('short_description.txt'), 80,
          singleLine: true);
    });

    test('short_description.txt passes fdroid lint\'s summary rules', () {
      // Strip only the line ending, so trailing spaces are still reported.
      final summary = _readText('short_description.txt')
          .replaceFirst(RegExp(r'\r?\n$'), '');
      expect(summaryLintProblems(summary), isEmpty);
    });

    test('full_description.txt is at most 4000 characters', () {
      _expectListingText(
          'full_description.txt', _readText('full_description.txt'), 4000);
    });

    test('full_description.txt counts match the app', () {
      final text = _readText('full_description.txt');
      int countBefore(String phrase) {
        final match = RegExp('(\\d+) $phrase').firstMatch(text);
        expect(match, isNotNull, reason: 'expected "<n> $phrase"');
        return int.parse(match!.group(1)!);
      }

      expect(countBefore('bundled bell sounds'),
          AudioService.bundledSounds.length);
      expect(countBefore('color palettes'), AppPalette.values.length);
      expect(
          countBefore('languages'), AppLocalizations.supportedLocales.length);
    });

    // Issue #225: turning the screen off pauses a session until the user
    // resumes it. Remove this test and the bullet (in every locale) once
    // #179 keeps sessions running with the screen locked.
    test('full_description.txt says the screen-off pause is planned to go',
        () {
      final timer = _readText('full_description.txt')
          .split('<b>')
          .firstWhere((s) => s.startsWith('Timer</b>'));
      expect(
          timer,
          contains('• Turning the screen off pauses the timer until you '
              'resume it. Keeping a session running with the screen locked '
              'is planned for a future version\n'));
    });

    // Issue #214: Gradle gives an app bundle or universal APK versionCode
    // N * 10 and each ABI's APK N * 10 + its digit. F-Droid and fastlane
    // supply both read changelogs/<versionCode>.txt, so the release's
    // changelog is <N*10>.txt, repeated for each ABI's code.
    test('has a changelog for the current versionCode, N * 10', () {
      final versionCode = versionCodeOf(File(_pubspec).readAsStringSync()) * 10;
      _expectListingText('changelogs/$versionCode.txt',
          _readText('changelogs/$versionCode.txt'), 500);
    });

    test('has the same changelog for each ABI\'s versionCode', () {
      final base = versionCodeOf(File(_pubspec).readAsStringSync()) * 10;
      final text = _readText('changelogs/$base.txt');
      for (final MapEntry(key: abi, value: (platform: _, :digit))
          in splitAbis.entries) {
        final code = base + digit;
        expect(_readText('changelogs/$code.txt'), text,
            reason: 'changelogs/$code.txt ($abi) must repeat '
                'changelogs/$base.txt');
      }
    });

    // default.txt is the fallback changelog that F-Droid and supply use for a
    // versionCode without its own file.
    test('changelog names are unpadded versionCodes or default.txt', () {
      final dir = Directory('$_enUs/changelogs');
      expect(dir.existsSync(), isTrue, reason: '${dir.path} is missing');
      for (final entry in dir.listSync()) {
        final name = entry.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
        expect(entry, isA<File>(),
            reason: 'changelogs/$name must be a <versionCode>.txt file');
        expect(RegExp(r'^([1-9]\d*|default)\.txt$').hasMatch(name), isTrue,
            reason: 'changelogs/$name must be named <versionCode>.txt '
                'or default.txt');
        _expectListingText(
            'changelogs/$name', (entry as File).readAsStringSync(), 500);
      }
    });

    test('images/icon.png is a 512x512 32-bit PNG with alpha', () {
      final file = File('$_enUs/images/icon.png');
      expect(file.existsSync(), isTrue, reason: '${file.path} is missing');
      final bytes = file.readAsBytesSync();
      expect(pngSize(bytes), (512, 512));
      expect((pngBitDepth(bytes), pngColorType(bytes)), (8, 6),
          reason: 'Google Play wants the high-res icon as a 32-bit RGBA PNG');
      expect(bytes.length, lessThanOrEqualTo(1024 * 1024),
          reason: 'Google Play rejects a high-res icon over 1024 KB');
    });

    test('images/featureGraphic.png is a 1024x500 24-bit PNG', () {
      final file = File('$_enUs/images/featureGraphic.png');
      expect(file.existsSync(), isTrue, reason: '${file.path} is missing');
      final bytes = file.readAsBytesSync();
      expect(pngSize(bytes), (1024, 500));
      expect((pngBitDepth(bytes), pngColorType(bytes)), (8, 2),
          reason: 'Google Play wants the feature graphic as a 24-bit PNG '
              'without alpha');
      expect(bytes.length, lessThanOrEqualTo(15 * 1024 * 1024),
          reason: 'Google Play rejects a feature graphic over 15 MB');
    });

    // Issue #169: Google Play requires at least two phone screenshots, F-Droid
    // shows them in order, and the issue asks for at least four (light and
    // dark). Play wants 24-bit PNGs without alpha, and rejects a screenshot
    // whose sides are under 320 or over 3840 pixels, or whose long side is
    // more than twice the short side.
    test('at least 4 portrait phone screenshots within Google Play limits', () {
      final dir = Directory('$_enUs/images/phoneScreenshots');
      expect(dir.existsSync(), isTrue, reason: '${dir.path} is missing');
      final files = dir.listSync().whereType<File>().toList();
      expect(files.length, greaterThanOrEqualTo(4));
      for (final file in files) {
        final name = file.uri.pathSegments.last;
        final bytes = file.readAsBytesSync();
        final size = pngSize(bytes);
        expect(size, isNotNull, reason: '$name must be a PNG');
        expect((pngBitDepth(bytes), pngColorType(bytes)), (8, 2),
            reason: '$name must be a 24-bit PNG without alpha, as Google '
                'Play requires');
        final (width, height) = size!;
        expect(height, greaterThan(width), reason: '$name must be portrait');
        expect(width, greaterThanOrEqualTo(320), reason: '$name is too small');
        expect(height, lessThanOrEqualTo(3840), reason: '$name is too large');
        expect(height, lessThanOrEqualTo(2 * width),
            reason: '$name is taller than 2:1, which Google Play rejects');
        expect(bytes.length, lessThanOrEqualTo(8 * 1024 * 1024),
            reason: 'Google Play rejects a screenshot over 8 MB');
      }
      final numbers = files
          .map((f) => int.parse(f.uri.pathSegments.last.split('.').first))
          .toList()
        ..sort();
      expect(numbers, List.generate(numbers.length, (i) => i + 1),
          reason: 'screenshots must be numbered 1..n with no gaps');
    });

    test('phone screenshots, if any, are numbered PNG or JPEG files', () {
      final dir = Directory('$_enUs/images/phoneScreenshots');
      if (!dir.existsSync()) return;
      for (final entry in dir.listSync()) {
        final name = entry.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
        expect(entry, isA<File>(),
            reason: 'phoneScreenshots/$name must be an image file');
        expect(RegExp(r'^\d+\.(png|jpe?g)$').hasMatch(name), isTrue,
            reason: 'phoneScreenshots/$name must be <n>.png or <n>.jpg');
      }
    });
  });

  group('translated listings', () {
    test('every supported locale but English has a listing directory', () {
      final appLocales = AppLocalizations.supportedLocales
          .map((l) => l.toLanguageTag())
          .where((tag) => tag != 'en')
          .toSet();
      expect(listingLocales.keys.toSet(), appLocales,
          reason: 'add a translated store listing for each new app locale');
      for (final dir in listingLocales.values) {
        expect(Directory('$_metadataRoot/$dir').existsSync(), isTrue,
            reason: 'fastlane/metadata/android/$dir/ is missing');
      }
    });

    test('no listing directory belongs to an unsupported locale', () {
      final dirs = Directory(_metadataRoot)
          .listSync()
          .whereType<Directory>()
          .map((d) => d.uri.pathSegments.lastWhere((s) => s.isNotEmpty))
          .toSet();
      expect(dirs, {'en-US', ...listingLocales.values});
    });

    for (final MapEntry(key: locale, value: dirName)
        in listingLocales.entries) {
      final dir = '$_metadataRoot/$dirName';
      group(dirName, () {
        test('title.txt is "Citta"', () {
          final title = _readText('title.txt', dir: dir);
          _expectListingText('$dirName/title.txt', title, 30, singleLine: true);
          expect(title.trim(), 'Citta');
        });

        test('short_description.txt fits and passes fdroid lint', () {
          final text = _readText('short_description.txt', dir: dir);
          _expectListingText('$dirName/short_description.txt', text, 80,
              singleLine: true);
          final summary = text.replaceFirst(RegExp(r'\r?\n$'), '');
          expect(summaryLintProblems(summary), isEmpty);
          expect(hasNonLatinSentencePunctuation(summary), isFalse,
              reason: 'avoid sentence punctuation in the summary');
        });

        test('full_description.txt fits the store limit', () {
          _expectListingText('$dirName/full_description.txt',
              _readText('full_description.txt', dir: dir), 4000);
        });

        test('descriptions are translated, not copied from en-US', () {
          final enShort = _readText('short_description.txt');
          final enFull = _readText('full_description.txt');
          final short = _readText('short_description.txt', dir: dir);
          final full = _readText('full_description.txt', dir: dir);
          expect(short.trim(), isNot(enShort.trim()));
          expect(full.trim(), isNot(enFull.trim()));
          for (final line in enFull.split('\n')) {
            if (line.trim().length < 20) continue;
            expect(full, isNot(contains(line.trim())),
                reason: 'untranslated en-US line: $line');
          }
          final script = _localeScripts[locale];
          if (script == null) {
            expect(_latinScriptLocales, contains(locale),
                reason: 'add $locale to _localeScripts, or to '
                    '_latinScriptLocales if it uses the Latin script');
            // Latin-script locales: the script check can't tell them from
            // English, so check the vocabulary instead.
            expect(englishWordShare(full, enFull), lessThan(0.4),
                reason: 'the full description reuses most of the en-US words');
            expect(englishWordShare(short, enShort), lessThan(0.4),
                reason: 'the short description reuses most of the en-US '
                    'words');
          } else {
            expect(_latinScriptLocales, isNot(contains(locale)));
            for (final (name, text) in [('short', short), ('full', full)]) {
              expect(scriptShare(text, script), greaterThan(0.7),
                  reason: 'the $name description should be mostly in the '
                      "locale's own script");
            }
          }
        });

        // The en-US group checks its numbers against the app (bells,
        // palettes, languages), so matching en-US keeps translations right.
        test('full_description.txt keeps the en-US numbers and sections', () {
          final enFull = _readText('full_description.txt');
          final full = _readText('full_description.txt', dir: dir);
          // Section by section, so a count can't move to another section,
          // but word order within a section is the translator's choice.
          List<List<int>> numbersBySection(String t) =>
              t.split('<b>').map((s) => numbersIn(s)..sort()).toList();
          expect(numbersBySection(full), numbersBySection(enFull),
              reason: 'the counts (bells, palettes, languages, AES-256, '
                  'Argon2id) must match the en-US listing, section by '
                  'section');
          expect('<b>'.allMatches(full).length, '<b>'.allMatches(enFull).length,
              reason: 'every en-US section needs a translated heading');
          expect('</b>'.allMatches(full).length,
              '</b>'.allMatches(enFull).length);
          int bullets(String t) => RegExp(r'^• ', multiLine: true)
              .allMatches(t)
              .length;
          int blankLines(String t) =>
              RegExp(r'^\s*$', multiLine: true).allMatches(t.trimRight()).length;
          expect(bullets(full), bullets(enFull),
              reason: 'every en-US bullet needs a translated bullet');
          // Per section too, so a bullet (such as #225's screen-off note)
          // can't go missing from one section while another gains one.
          List<int> bulletsBySection(String t) =>
              t.split('<b>').map(bullets).toList();
          expect(bulletsBySection(full), bulletsBySection(enFull),
              reason: 'each section needs as many bullets as in en-US');
          expect(blankLines(full), blankLines(enFull),
              reason: 'the paragraphs must match the en-US listing');
        });
      });
    }
  });

  test('docs/RELEASING.md leaves the non-Play listings out of a Play upload',
      () {
    final doc = File(_releasingDoc).readAsStringSync();
    final rmLines = doc
        .split('\n')
        .where((line) => line.startsWith(r'rm -rf "$meta"/'))
        .toList();
    expect(rmLines, hasLength(1),
        reason: 'expected one rm -rf "\$meta"/... line in the Play upload');
    final removed = RegExp(r'"\$meta"/(\S+)')
        .allMatches(rmLines.single)
        .map((m) => m.group(1)!)
        .toSet();
    expect(removed, playUnsupportedListings);
    for (final dir in playUnsupportedListings) {
      expect(listingLocales[dir], dir,
          reason: '$dir has no Play code, so its directory is the app code');
    }
  });

  test('docs/RELEASING.md renames the Hebrew listing for a Play upload', () {
    expect(listingLocales['he'], 'he');
    expect(File(_releasingDoc).readAsStringSync(), contains(_playHebrewRename),
        reason: 'Play only accepts Hebrew as iw-IL');
  });

  test('docs/RELEASING.md says to keep the translated listings in sync', () {
    final doc = File(_releasingDoc).readAsStringSync();
    expect(doc, contains('every translated listing'));
  });

  test('docs/RELEASING.md tells the release bump to add the changelog', () {
    final doc = File(_releasingDoc).readAsStringSync();
    expect(doc, contains('fastlane/metadata/android/en-US/changelogs/<N*10>.txt'));
  });
}
