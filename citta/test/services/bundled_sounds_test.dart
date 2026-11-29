import 'dart:io';

import 'package:citta/l10n/app_localizations.dart';
import 'package:citta/screens/settings/bells_section.dart';
import 'package:citta/services/audio_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AudioService bundled sounds', () {
    test('offers the Indian temple bell family of sounds', () {
      const expected = {
        'shiva_bells': 'assets/sounds/shiva-bells.mp3',
        'hindu_temple_bells': 'assets/sounds/hindu-temple-bells.mp3',
        'ghanta': 'assets/sounds/ghanta.mp3',
        'brass_bell': 'assets/sounds/brass-bell.mp3',
      };
      expected.forEach((key, path) {
        expect(AudioService.bundledSounds[key], path, reason: key);
      });
    });

    test('every bundled sound file exists on disk', () {
      for (final path in AudioService.bundledSounds.values) {
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    });
  });

  group('localizedBellSoundName', () {
    final en = lookupAppLocalizations(const Locale('en'));

    test('keeps the existing English names', () {
      const expected = {
        'bell_meditation': 'Bell Meditation',
        'bright_tibetan_bell': 'Bright Tibetan Bell',
        'flat_tibetan_singing_bowl': 'Flat Tibetan Singing Bowl',
        'indian_temple_bell': 'Indian Temple Bell',
        'singing_bell': 'Singing Bell',
        'temple_bells': 'Temple Bells',
        'wind_chime': 'Wind Chime',
        'shiva_bells': 'Shiva Bells',
        'hindu_temple_bells': 'Hindu Temple Bells',
        'ghanta': 'Ghanta (Puja Bell)',
        'brass_bell': 'Brass Bell',
      };
      expect(expected.keys.toSet(), AudioService.bundledSounds.keys.toSet());
      expected.forEach((key, name) {
        expect(localizedBellSoundName(en, key), name, reason: key);
      });
    });

    test('every bundled sound has a localized name in every locale', () {
      for (final locale in AppLocalizations.supportedLocales) {
        final l10n = lookupAppLocalizations(locale);
        for (final key in AudioService.bundledSounds.keys) {
          final name = localizedBellSoundName(l10n, key);
          expect(name, isNotEmpty, reason: '$locale/$key');
          expect(name, isNot(key), reason: '$locale/$key');
        }
      }
    });

    test('every non-English locale translates every bundled sound name', () {
      for (final locale in AppLocalizations.supportedLocales) {
        if (locale.languageCode == 'en') continue;
        final l10n = lookupAppLocalizations(locale);
        for (final key in AudioService.bundledSounds.keys) {
          expect(localizedBellSoundName(l10n, key),
              isNot(localizedBellSoundName(en, key)),
              reason: '$locale/$key is still English');
        }
        expect(l10n.settingsBellCustomFile, isNot(en.settingsBellCustomFile),
            reason: '$locale/settingsBellCustomFile is still English');
      }
    });

    test('falls back to the raw key for an unknown sound', () {
      expect(localizedBellSoundName(en, 'not_a_sound'), 'not_a_sound');
    });
  });
}
