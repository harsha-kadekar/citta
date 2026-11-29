import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:citta/l10n/app_localizations.dart';

// Issue #134 review: count-bearing strings must agree with the count. In
// several locales the CLDR "one" category also covers 0 (pt: i = 0..1,
// gu: i = 0 or n = 1, fr: i = 0,1), so an `=1{...}` branch alone would render
// the singular for a count of 0, e.g. "0 citação própria".
void main() {
  AppLocalizations l10n(String locale) =>
      lookupAppLocalizations(Locale(locale));

  group('User quote count (settingsUserQuotes)', () {
    test('Portuguese uses the plural for 0 and the singular for 1', () {
      expect(l10n('pt').settingsUserQuotes(0), '0 citações próprias');
      expect(l10n('pt').settingsUserQuotes(1), '1 citação própria');
      expect(l10n('pt').settingsUserQuotes(3), '3 citações próprias');
    });

    test('Gujarati uses the plural for 0 and the singular for 1', () {
      expect(l10n('gu').settingsUserQuotes(0), '0 પોતાના અવતરણો');
      expect(l10n('gu').settingsUserQuotes(1), '1 પોતાનું અવતરણ');
    });

    test('Spanish and Italian use the plural for 0 and the singular for 1', () {
      expect(l10n('es').settingsUserQuotes(0), '0 citas propias');
      expect(l10n('es').settingsUserQuotes(1), '1 cita propia');
      expect(l10n('it').settingsUserQuotes(0), '0 citazioni personali');
      expect(l10n('it').settingsUserQuotes(1), '1 citazione personale');
    });
  });

  group('Minute durations (settingsDurationMinutes)', () {
    test('Romance languages use the singular for 1 minute', () {
      expect(l10n('es').settingsDurationMinutes(1), '1 minuto');
      expect(l10n('es').settingsDurationMinutes(10), '10 minutos');
      expect(l10n('it').settingsDurationMinutes(1), '1 minuto');
      expect(l10n('pt').settingsDurationMinutes(1), '1 minuto');
      expect(l10n('pt').settingsDurationMinutes(0), '0 minutos');
      expect(l10n('fr').settingsDurationMinutes(1), '1 minute');
      expect(l10n('fr').settingsDurationMinutes(10), '10 minutes');
    });
  });

  group('Delete confirmation (historyDeleteConfirm)', () {
    test('Russian agrees the noun with the count', () {
      expect(l10n('ru').historyDeleteConfirm(1), startsWith('Удалить 1 сессию?'));
      expect(l10n('ru').historyDeleteConfirm(3), startsWith('Удалить 3 сессии?'));
      expect(l10n('ru').historyDeleteConfirm(5), startsWith('Удалить 5 сессий?'));
    });
  });
}
