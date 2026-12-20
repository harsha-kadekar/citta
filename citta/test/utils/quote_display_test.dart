import 'package:citta/models/quote_model.dart';
import 'package:citta/utils/quote_display.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

QuoteModel _quote({
  String originalText = 'original',
  String originalLanguage = 'sanskrit',
  String translation = 'translation',
  bool userAdded = false,
}) =>
    QuoteModel(
      id: 'q',
      source: 's',
      reference: 'r',
      originalText: originalText,
      originalLanguage: originalLanguage,
      translation: translation,
      userAdded: userAdded,
    );

/// Every language the add-quote screen can store, with its app locale code.
const _storedLanguages = {
  'english': 'en',
  'hindi': 'hi',
  'kannada': 'kn',
  'sanskrit': 'sa',
  'telugu': 'te',
  'tamil': 'ta',
  'malayalam': 'ml',
  'marathi': 'mr',
  'gujarati': 'gu',
  'odia': 'or',
  'bengali': 'bn',
  'tulu': 'tcy',
  'konkani': 'kok',
  'urdu': 'ur',
  'assamese': 'as',
  'punjabi': 'pa',
  'maithili': 'mai',
  'french': 'fr',
  'german': 'de',
  'italian': 'it',
  'spanish': 'es',
  'portuguese': 'pt',
  'russian': 'ru',
  'arabic': 'ar',
  'japanese': 'ja',
  'chinese': 'zh',
  'hebrew': 'he',
};

void main() {
  group('quoteDisplayText', () {
    test('a Sanskrit quote shows its original only in Sanskrit', () {
      for (final code in _storedLanguages.values) {
        expect(quoteDisplayText(_quote(), Locale(code)),
            code == 'sa' ? 'original' : 'translation',
            reason: 'app language $code');
      }
    });

    test('every language a user can pick for a quote matches its app locale',
        () {
      _storedLanguages.forEach((stored, code) {
        final quote = _quote(originalLanguage: stored, userAdded: true);
        expect(quoteDisplayText(quote, Locale(code)), 'original',
            reason: '$stored quote, app language $code');
        final otherCode = code == 'en' ? 'fr' : 'en';
        expect(quoteDisplayText(quote, Locale(otherCode)), 'translation',
            reason: '$stored quote, app language $otherCode');
      });
    });

    test('a region in the locale does not matter', () {
      final quote = _quote(originalLanguage: 'portuguese', userAdded: true);
      expect(quoteDisplayText(quote, const Locale('pt', 'BR')), 'original');
    });

    test('"other" and unknown languages show the translation', () {
      for (final stored in ['other', 'system', 'klingon', '']) {
        expect(
            quoteDisplayText(_quote(originalLanguage: stored, userAdded: true),
                const Locale('en')),
            'translation',
            reason: 'stored language "$stored"');
      }
    });

    test('a quote without a translation shows the original', () {
      for (final translation in ['', '  \n']) {
        expect(
            quoteDisplayText(_quote(translation: translation, userAdded: true),
                const Locale('en')),
            'original');
      }
    });

    test('a blank original falls back to the translation', () {
      expect(
          quoteDisplayText(_quote(originalText: ' ', userAdded: true),
              const Locale('sa')),
          'translation');
    });
  });
}
