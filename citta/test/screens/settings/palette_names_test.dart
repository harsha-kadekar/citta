import 'package:citta/l10n/app_localizations.dart';
import 'package:citta/screens/settings/palette_picker.dart';
import 'package:citta/theme/app_palette.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('localizedPaletteName', () {
    final en = lookupAppLocalizations(const Locale('en'));

    test('keeps the existing English names', () {
      expect({
        for (final palette in AppPalette.values)
          palette: localizedPaletteName(en, palette),
      }, {
        AppPalette.sage: 'Sage',
        AppPalette.ocean: 'Ocean',
        AppPalette.lavender: 'Lavender',
        AppPalette.clay: 'Clay',
        AppPalette.slate: 'Slate',
        AppPalette.amber: 'Amber',
        AppPalette.forest: 'Forest',
      });
    });

    test('every locale names every palette distinctly', () {
      for (final locale in AppLocalizations.supportedLocales) {
        final l10n = lookupAppLocalizations(locale);
        final names = {
          for (final palette in AppPalette.values)
            localizedPaletteName(l10n, palette).trim(),
        };
        expect(names, isNot(contains('')), reason: '$locale');
        expect(names.length, AppPalette.values.length, reason: '$locale');
      }
    });

    test('every non-English locale translates every palette name', () {
      for (final locale in AppLocalizations.supportedLocales) {
        if (locale.languageCode == 'en') continue;
        final l10n = lookupAppLocalizations(locale);
        for (final palette in AppPalette.values) {
          expect(localizedPaletteName(l10n, palette),
              isNot(localizedPaletteName(en, palette)),
              reason: '$locale/${palette.name} is still English');
        }
      }
    });
  });
}
