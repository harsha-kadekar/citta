import 'dart:io';
import 'dart:typed_data';

import 'package:citta/l10n/app_localizations.dart';
import 'package:citta/services/audio_service.dart';
import 'package:citta/theme/app_palette.dart';
import 'package:flutter_test/flutter_test.dart';

// Issue #113: F-Droid (and fastlane `supply` for Google Play) read the store
// listing from `fastlane/metadata/android/<locale>/` at the repo root. These
// tests keep the en-US listing within the stores' limits and make every
// version bump ship a changelog for its versionCode.

// `flutter test` runs with citta/ as the working directory; fastlane/ and
// docs/ live at the repo root.
const _enUs = '../fastlane/metadata/android/en-US';
const _pubspec = 'pubspec.yaml';
const _releasingDoc = '../docs/RELEASING.md';

/// Tags F-Droid's description renderer prohibits.
const _prohibitedTags = [
  'applet', 'base', 'body', 'button', 'embed', 'form', 'head', 'html', //
  'iframe', 'img', 'input', 'link', 'object', 'picture', 'script', 'source',
  'style', 'svg', 'video',
];

/// Reads a listing text file, failing with a clear message if it's missing.
String _readText(String relativePath) {
  final file = File('$_enUs/$relativePath');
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

    test('has a changelog for the current pubspec versionCode', () {
      final versionCode = versionCodeOf(File(_pubspec).readAsStringSync());
      _expectListingText('changelogs/$versionCode.txt',
          _readText('changelogs/$versionCode.txt'), 500);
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

  test('docs/RELEASING.md tells the release bump to add the changelog', () {
    final doc = File(_releasingDoc).readAsStringSync();
    expect(doc, contains('fastlane/metadata/android/en-US/changelogs/<N>.txt'));
  });
}
