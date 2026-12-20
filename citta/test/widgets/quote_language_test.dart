import 'package:citta/l10n/app_localizations.dart';
import 'package:citta/l10n/fallback_localizations_delegate.dart';
import 'package:citta/models/quote_model.dart';
import 'package:citta/screens/splash_screen.dart';
import 'package:citta/widgets/quote_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

// Issue #191: the opening screen and the home screen's quote card show each
// quote once, in the app's language where that text exists.

const _original = 'योगश्चित्तवृत्तिनिरोधः';
const _translation = 'Yoga is the stilling of the mind';
const _reference = '— 1.2';

const _bundled = QuoteModel(
  id: 'bundled-1',
  source: 'yoga_sutras',
  reference: '1.2',
  originalText: _original,
  translation: _translation,
);

QuoteModel _userQuote(String language, {String translation = _translation}) =>
    QuoteModel(
      id: 'user-1',
      source: 'personal',
      reference: '1.2',
      originalText: _original,
      originalLanguage: language,
      translation: translation,
      userAdded: true,
    );

/// Same locale setup as CittaApp. A null [locale] is "system default".
Widget _app(Widget home, Locale? locale) => MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        GlobalWidgetsLocalizations.delegate,
        FallbackCupertinoLocalizationsDelegate(),
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

void _expectOnly(String shown) {
  final hidden = shown == _original ? _translation : _original;
  expect(find.text(shown), findsOneWidget);
  expect(find.text(hidden), findsNothing);
  expect(find.text(_reference), findsOneWidget);
}

void main() {
  final screens = <String, Widget Function(QuoteModel)>{
    'SplashScreen': (q) => SplashScreen(quote: q, onDismiss: () {}),
    'QuoteCard': (q) => Scaffold(body: QuoteCard(quote: q)),
  };

  screens.forEach((name, build) {
    group(name, () {
      Future<void> pump(WidgetTester tester, QuoteModel quote, String? code) =>
          tester
              .pumpWidget(_app(build(quote), code == null ? null : Locale(code)))
              .then((_) => tester.pumpAndSettle());

      testWidgets('Sanskrit shows only the original', (tester) async {
        await pump(tester, _bundled, 'sa');
        _expectOnly(_original);
      });

      testWidgets('English shows only the translation', (tester) async {
        await pump(tester, _bundled, 'en');
        _expectOnly(_translation);
      });

      testWidgets('a language without quote translations shows the English one',
          (tester) async {
        await pump(tester, _bundled, 'hi');
        _expectOnly(_translation);
      });

      testWidgets('a user quote shows its translation', (tester) async {
        await pump(tester, _userQuote('kannada'), 'en');
        _expectOnly(_translation);
      });

      testWidgets('a user quote in the app language shows the original',
          (tester) async {
        await pump(tester, _userQuote('kannada'), 'kn');
        _expectOnly(_original);
      });

      testWidgets('a user quote without a translation shows the original',
          (tester) async {
        await pump(tester, _userQuote('kannada', translation: ''), 'en');
        _expectOnly(_original);
      });

      testWidgets('switching the app language switches the text',
          (tester) async {
        await pump(tester, _bundled, 'en');
        _expectOnly(_translation);
        await pump(tester, _bundled, 'sa');
        _expectOnly(_original);
        await pump(tester, _bundled, 'en');
        _expectOnly(_translation);
      });

      testWidgets('system default follows the device language', (tester) async {
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        tester.platformDispatcher.localesTestValue = const [
          Locale('sa', 'IN')
        ];
        await pump(tester, _bundled, null);
        _expectOnly(_original);

        tester.platformDispatcher.localesTestValue = const [
          Locale('en', 'US')
        ];
        await tester.pumpAndSettle();
        _expectOnly(_translation);
      });
    });
  });
}
