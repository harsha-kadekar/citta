import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Issue #90: the 59 keys that `flutter gen-l10n`'s untranslated-messages-file
// report currently lists as missing from every non-English locale. Keys were
// added across issues #51-#59 and #64-#66 with translations left for a later
// batch pass; this test locks that pass in and prevents the backlog from
// silently regrowing for these specific keys.
const _keysUnderTest = <String>{
  'firstTimeSetupSubtitle',
  'firstTimeSetupThemeSectionTitle',
  'firstTimeSetupEncryptionAlreadyEnabledNotice',
  'firstTimeSetupContinueButton',
  'settingsColorPalette',
  'settingsExportChooseTitle',
  'settingsExportChooseMsg',
  'settingsExportChoosePlain',
  'settingsExportChooseEncrypted',
  'settingsImportEncryptedTitle',
  'settingsImportEncryptedSubtitle',
  'settingsImportEncryptedInputLabel',
  'settingsImportEncryptedSubmitButton',
  'settingsImportEncryptedErrorEmpty',
  'settingsImportEncryptedErrorWrong',
  'encryptionToggleTitle',
  'encryptionToggleSubtitle',
  'encryptionPasswordLabel',
  'encryptionConfirmPasswordLabel',
  'encryptionEnableButton',
  'encryptionErrorEmpty',
  'encryptionErrorTooShort',
  'encryptionErrorMismatch',
  'encryptionErrorGeneric',
  'recoveryKeyScreenTitle',
  'recoveryKeyWarning',
  'recoveryKeyCopyButton',
  'recoveryKeyShareButton',
  'recoveryKeyAckLabel',
  'recoveryKeyContinueButton',
  'recoveryKeyErrorGeneric',
  'unlockTitle',
  'unlockSubtitle',
  'unlockInputLabel',
  'unlockSubmitButton',
  'unlockErrorEmpty',
  'unlockErrorGeneric',
  'unlockErrorCorrupted',
  'settingsEncryptionTitle',
  'settingsEncryptionSubtitleEnabled',
  'settingsEncryptionSubtitleDisabled',
  'enableEncryptionScreenTitle',
  'settingsEncryptionDisableConfirmTitle',
  'settingsEncryptionDisableConfirmMessage',
  'settingsEncryptionDisableConfirmButton',
  'settingsEncryptionDisableError',
  'settingsChangePasswordTitle',
  'settingsChangePasswordSubtitle',
  'changePasswordScreenTitle',
  'changePasswordCurrentLabel',
  'changePasswordNewLabel',
  'changePasswordConfirmLabel',
  'changePasswordSubmitButton',
  'changePasswordErrorEmpty',
  'changePasswordErrorTooShort',
  'changePasswordErrorMismatch',
  'changePasswordErrorWrongCurrent',
  'changePasswordErrorGeneric',
  'changePasswordSuccess',
};

// Issue #134: (locale, key) pairs whose genuine translation is legitimately
// identical to the English string, so equality there is not evidence of an
// untranslated fallback. Every entry needs a reason; anything not listed here
// that equals the English value in a non-English locale fails the test below.
// Non-Latin-script locales have no entries: an English value there is always
// an untranslated string.

// Sanskrit terms kept in Latin-script transliteration, as in English.
const _sanskritTerms = <String>{
  'navDhyana',
  'splashGreeting',
  'splashGreetingWithName',
};

// Language names that are spelled the same in German, French, Spanish,
// Italian and Portuguese as in English (per locale below).
const _sameLanguageNames = <String, Set<String>>{
  'de': {
    'langHindi', 'langGujarati', 'langOdia', 'langTulu', 'langMaithili',
    'langTelugu', 'langMalayalam', 'langMarathi', 'langKonkani', 'langUrdu',
    'langPunjabi', 'langKannada', 'langTamil', 'langSanskrit',
  },
  'fr': {
    'langHindi', 'langGujarati', 'langOdia', 'langTulu', 'langMaithili',
    'langMalayalam', 'langMarathi', 'langKonkani', 'langKannada',
    'langSanskrit', 'langBengali',
  },
  'es': {
    'langHindi', 'langGujarati', 'langOdia', 'langTulu', 'langMaithili',
    'langTelugu', 'langMalayalam', 'langMarathi', 'langKonkani', 'langUrdu',
    'langPunjabi', 'langTamil',
  },
  'it': {
    'langHindi', 'langGujarati', 'langOdia', 'langTulu', 'langMaithili',
    'langTelugu', 'langMalayalam', 'langMarathi', 'langKonkani', 'langUrdu',
    'langPunjabi', 'langKannada', 'langTamil', 'langAssamese',
  },
  'pt': {
    'langHindi', 'langGujarati', 'langOdia', 'langTulu', 'langMaithili',
    'langTelugu', 'langUrdu', 'langPunjabi', 'langBengali',
  },
};

// Ordinary words and abbreviations that are the correct, native term in the
// target language and happen to match English.
const _sameWords = <String, Set<String>>{
  // German: Timer, Name, System, Countdown and Tags are standard German.
  'de': {
    'settingsTimer', 'settingsName', 'settingsThemeSystem',
    'settingsCountdown', 'homeCountdown', 'sessionCountdown', 'settingsTags',
    'notesTags',
  },
  // French: "Source", "min" and "Notes" are French.
  'fr': {'addQuoteSource', 'homeMin', 'sessionNotes'},
  // "min" is the standard minutes abbreviation in these languages.
  'es': {'homeMin'},
  'pt': {'homeMin'},
  // Italian: "min" abbreviation; "Timer" and "Password" are standard loanwords.
  'it': {'homeMin', 'settingsTimer', 'encryptionPasswordLabel'},
};

// Names from Karnataka used for color palettes (issue #197), spelled the same
// in every Latin-script language.
const _paletteProperNames = {'paletteHoysala', 'paletteRangoli', 'paletteIlkal'};

final Set<(String, String)> _allowedSameAsEnglish = {
  for (final locale in ['de', 'es', 'fr', 'it', 'pt'])
    for (final key in _paletteProperNames) (locale, key),
  for (final locale in _sameLanguageNames.keys)
    for (final key in _sanskritTerms) (locale, key),
  for (final MapEntry(key: locale, value: keys) in _sameLanguageNames.entries)
    for (final key in keys) (locale, key),
  for (final MapEntry(key: locale, value: keys) in _sameWords.entries)
    for (final key in keys) (locale, key),
};

void main() {
  final l10nDir = Directory('lib/l10n');
  final enJson = jsonDecode(File('${l10nDir.path}/app_en.arb').readAsStringSync())
      as Map<String, dynamic>;
  final enKeys = enJson.keys.where((k) => !k.startsWith('@')).toSet();

  final localeFiles = l10nDir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb') && !f.path.endsWith('app_en.arb'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  group('Locale ARB files have no untranslated keys (issue #90)', () {
    test('setup sanity: there are 26 non-English locale files', () {
      expect(localeFiles.length, equals(26));
    });

    test('setup sanity: the tracked key set is exactly the 59 keys under test', () {
      expect(_keysUnderTest.length, equals(59));
      for (final key in _keysUnderTest) {
        expect(enKeys, contains(key),
            reason: '$key should exist in app_en.arb');
      }
    });

    for (final file in localeFiles) {
      final locale = file.uri.pathSegments.last
          .replaceFirst('app_', '')
          .replaceFirst('.arb', '');

      test('$locale has a genuine translation for every tracked key', () {
        final json =
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

        final missing = <String>[];
        final copiedFromEnglish = <String>[];
        for (final key in _keysUnderTest) {
          if (!json.containsKey(key)) {
            missing.add(key);
            continue;
          }
          if (json[key] == enJson[key] &&
              !_allowedSameAsEnglish.contains((locale, key))) {
            copiedFromEnglish.add(key);
          }
        }

        expect(missing, isEmpty,
            reason: 'Locale "$locale" is missing translations for: $missing');
        expect(copiedFromEnglish, isEmpty,
            reason:
                'Locale "$locale" copies the English fallback (untranslated) for: $copiedFromEnglish');
      });
    }
  });

  group('No locale value is copied from English (issue #134)', () {
    final localeJson = {
      for (final file in localeFiles)
        file.uri.pathSegments.last
                .replaceFirst('app_', '')
                .replaceFirst('.arb', ''):
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
    };

    for (final MapEntry(key: locale, value: json) in localeJson.entries) {
      test('$locale has no value identical to English outside the allowlist',
          () {
        // A dropped key falls back to English at runtime just like a copied
        // value does, so it must fail here too.
        final missing = [
          for (final key in enKeys)
            if (!json.containsKey(key)) key,
        ];
        expect(missing, isEmpty,
            reason: 'Locale "$locale" is missing ${missing.length} key(s), '
                'which fall back to English: $missing');

        final copied = [
          for (final key in enKeys)
            if (json[key] == enJson[key] &&
                !_allowedSameAsEnglish.contains((locale, key)))
              key,
        ];
        expect(copied, isEmpty,
            reason: 'Locale "$locale" copies the English value for '
                '${copied.length} key(s): $copied');
      });
    }

    test('every allowlist entry is a real key that still matches English', () {
      final stale = [
        for (final (locale, key) in _allowedSameAsEnglish)
          if (!localeJson.containsKey(locale) ||
              !enKeys.contains(key) ||
              localeJson[locale]![key] != enJson[key])
            '$locale.$key',
      ];
      expect(stale, isEmpty,
          reason: 'Allowlist entries that no longer apply (remove them): '
              '$stale');
    });
  });

  group('Non-Latin-script locales contain no English words (issue #134)', () {
    // A partially-copied English value (e.g. "Write about your experience..."
    // in place of the full English sentence) slips past the exact-equality
    // check above. In these locales any run of Latin letters is English, apart
    // from the brand and format names below and ICU message syntax.
    const nonLatinLocales = <String>{
      'ar', 'as', 'bn', 'gu', 'he', 'hi', 'ja', 'kn', 'kok', 'mai', 'ml',
      'mr', 'or', 'pa', 'ru', 'sa', 'ta', 'tcy', 'te', 'ur', 'zh',
    };
    final allowedLatinTokens =
        RegExp(r'\b(Citta|JSON|Markdown)\b', caseSensitive: false);
    final icuSyntax = RegExp(
        r'\{\w+\}|\{\w+,\s*(plural|selectordinal|select),(\s*offset:\d+)?|'
        r'\b(zero|one|two|few|many|other)\{|=\d+\{');
    final latinWord = RegExp(r'[A-Za-z]+');

    // Locales written in Latin script, where English-looking words can be
    // genuine; they rely on the exact-equality check above instead.
    const latinLocales = <String>{'de', 'es', 'fr', 'it', 'pt'};

    test('every locale file is classified as Latin or non-Latin script', () {
      final locales = {
        for (final file in localeFiles)
          file.uri.pathSegments.last
              .replaceFirst('app_', '')
              .replaceFirst('.arb', ''),
      };
      expect(nonLatinLocales.intersection(latinLocales), isEmpty);
      expect(locales, equals(nonLatinLocales.union(latinLocales)),
          reason: 'Add each new locale to nonLatinLocales or latinLocales');
    });

    for (final locale in nonLatinLocales) {
      test('$locale values have no stray English words', () {
        final json = jsonDecode(
                File('${l10nDir.path}/app_$locale.arb').readAsStringSync())
            as Map<String, dynamic>;
        final offenders = <String>[];
        for (final key in enKeys) {
          final stripped = ((json[key] as String?) ?? '')
              .replaceAll(icuSyntax, ' ')
              .replaceAll(allowedLatinTokens, ' ');
          if (latinWord.hasMatch(stripped)) {
            offenders.add('$key: "${json[key]}"');
          }
        }
        expect(offenders, isEmpty,
            reason: 'Locale "$locale" has English text in: $offenders');
      });
    }
  });

  group('German register consistency (issue #90 review)', () {
    // app_de.arb has always addressed the user formally (Sie/Ihr) - e.g.
    // welcomeNameHint: "Geben Sie Ihren Namen ein". A batch of translations
    // must not introduce the informal du/dein register alongside it.
    final informalMarker = RegExp(r'\b(du|dein\w*|dir|dich|lass)\b', caseSensitive: false);

    test('new keys use the formal Sie/Ihr register, not informal du/dein', () {
      final json = jsonDecode(File('lib/l10n/app_de.arb').readAsStringSync())
          as Map<String, dynamic>;

      final informal = <String>[];
      for (final key in _keysUnderTest) {
        final value = json[key] as String;
        if (informalMarker.hasMatch(value)) {
          informal.add('$key: "$value"');
        }
      }

      expect(informal, isEmpty,
          reason: 'German strings using informal register (expected formal '
              'Sie/Ihr throughout): $informal');
    });
  });
}
