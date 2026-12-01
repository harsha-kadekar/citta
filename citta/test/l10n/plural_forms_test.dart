import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:citta/l10n/app_localizations.dart';

// Issue #134 review: count-bearing strings must agree with the count. In
// several locales the CLDR "one" category also covers 0 (pt: i = 0..1,
// gu and kn: i = 0 or n = 1, fr: i = 0,1), so an `=1{...}` branch alone would
// render the singular for a count of 0, e.g. "0 citação própria".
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

  // Issue #156: Russian and Arabic need their full CLDR plural categories;
  // an `=1`/`other` pair gets most counts wrong ("3 дней", "11 أيام").
  group('Day unit (statsDays)', () {
    test('Russian uses one/few/many forms', () {
      final ru = l10n('ru');
      const expected = {
        0: 'дней',
        1: 'день',
        2: 'дня',
        3: 'дня',
        5: 'дней',
        11: 'дней',
        12: 'дней',
        14: 'дней',
        21: 'день',
        22: 'дня',
        25: 'дней',
        111: 'дней',
      };
      expected.forEach((count, form) {
        expect(ru.statsDays(count), form, reason: 'count=$count');
      });
    });

    test('Arabic uses zero/one/two/few/many/other forms', () {
      final ar = l10n('ar');
      const expected = {
        0: 'يوم',
        1: 'يوم',
        2: 'يومان',
        3: 'أيام',
        11: 'يومًا',
        100: 'يوم',
      };
      expected.forEach((count, form) {
        expect(ar.statsDays(count), form, reason: 'count=$count');
      });
    });

    // Issue #158: Portuguese CLDR "one" covers 0, so `=1{dia}` alone gave
    // "0 dia"; an `=0` override keeps 0 plural.
    test('Portuguese uses the plural for 0 and 2+, the singular for 1', () {
      final pt = l10n('pt');
      const expected = {0: 'dias', 1: 'dia', 2: 'dias', 5: 'dias'};
      expected.forEach((count, form) {
        expect(pt.statsDays(count), form, reason: 'count=$count');
      });
    });

    // Issue #158: the stat card always shows the number before the unit, so
    // Hebrew keeps the plural ימים for 2 ("2 ימים"). The dual יומיים already
    // means "two days" and would double up as "2 יומיים".
    test('Hebrew uses the plural, not the dual, next to a shown number', () {
      final he = l10n('he');
      const expected = {0: 'ימים', 1: 'יום', 2: 'ימים', 3: 'ימים', 10: 'ימים'};
      expected.forEach((count, form) {
        expect(he.statsDays(count), form, reason: 'count=$count');
      });
    });

    // Issue #166: Kannada CLDR "one" covers 0 (i = 0 or n = 1), so `=1{ದಿನ}`
    // alone gave "0 ದಿನ"; an `=0` override keeps 0 plural.
    test('Kannada uses the plural for 0 and 2+, the singular for 1', () {
      final kn = l10n('kn');
      const expected = {0: 'ದಿನಗಳು', 1: 'ದಿನ', 2: 'ದಿನಗಳು', 5: 'ದಿನಗಳು'};
      expected.forEach((count, form) {
        expect(kn.statsDays(count), form, reason: 'count=$count');
      });
    });

    // Issue #166: a locale whose singular and plural differ must not show the
    // singular for a zero streak, unless that is correct for the language.
    // Scope: statsDays only; a locale counts as having a distinct plural if
    // any of 2, 5 or 11 gives a form other than the singular.
    // Other count strings are checked case by case in their own groups above.
    test('no locale with a distinct plural shows the singular for 0', () {
      // Locale -> its expected form for 0, asserted so a stale or mistyped
      // exemption fails instead of silently hiding a locale.
      const singularForZeroIsCorrect = {
        // French uses the singular for 0 ("0 jour"); CLDR fr "one" is i = 0,1.
        'fr': 'jour',
        // Arabic has its own zero form, chosen deliberately in issue #156.
        'ar': 'يوم',
      };
      singularForZeroIsCorrect.forEach((code, zeroForm) {
        expect(l10n(code).statsDays(0), zeroForm, reason: 'exempt $code');
      });
      final offenders = <String>[];
      for (final locale in AppLocalizations.supportedLocales) {
        final code = locale.languageCode;
        if (singularForZeroIsCorrect.containsKey(code)) continue;
        final l = lookupAppLocalizations(locale);
        final singular = l.statsDays(1);
        final hasDistinctPlural =
            [2, 5, 11].any((n) => l.statsDays(n) != singular);
        if (hasDistinctPlural && l.statsDays(0) == singular) {
          offenders.add(code);
        }
      }
      expect(offenders, isEmpty);
    });
  });

  group('Other Russian and Arabic count strings (issue #156 audit)', () {
    test('Russian interval agrees the adjective with the count', () {
      expect(l10n('ru').settingsIntervalEvery(1), 'Каждую 1 мин');
      expect(l10n('ru').settingsIntervalEvery(21), 'Каждую 21 мин');
      expect(l10n('ru').settingsIntervalEvery(3), 'Каждые 3 мин');
    });

    test('Arabic delete confirmation uses dual, few and singular forms', () {
      expect(l10n('ar').historyDeleteConfirm(2), startsWith('حذف جلستين؟'));
      expect(l10n('ar').historyDeleteConfirm(3), startsWith('حذف 3 جلسات؟'));
      expect(l10n('ar').historyDeleteConfirm(11), startsWith('حذف 11 جلسة؟'));
    });
  });
}
