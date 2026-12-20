import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:citta/models/quote_model.dart';
import 'package:citta/theme/app_theme.dart';
import 'package:citta/widgets/quote_card.dart';

const _quote = QuoteModel(
  id: 'q1',
  source: 'Gita',
  reference: '2.47',
  originalText: 'karmanye vadhikaraste',
  translation: 'You have a right to action alone',
);

Widget _app(ThemeData theme) => MaterialApp(
      theme: theme,
      home: const Scaffold(body: QuoteCard(quote: _quote)),
    );

/// The card's own surface [Container].
Finder _cardContainer() => find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          (widget.decoration as BoxDecoration?)?.boxShadow != null,
    );

void main() {
  group('QuoteCard — light theme colors', () {
    testWidgets('card surface and shadow use the light theme colors',
        (tester) async {
      await tester.pumpWidget(_app(AppTheme.lightTheme()));

      final container = tester.widget<Container>(_cardContainer());
      final decoration = container.decoration as BoxDecoration;

      expect(decoration.color, AppColors.surface,
          reason: 'card background must come from colorScheme.surface');
      expect(decoration.boxShadow!.single.color, AppColors.cardShadow,
          reason: 'card shadow must come from adaptiveColors.cardShadow');
    });

    testWidgets('text styles use the light theme colors', (tester) async {
      await tester.pumpWidget(_app(AppTheme.lightTheme()));

      final text = tester.widget<Text>(find.text(_quote.translation));
      expect(text.style?.color, AppColors.textPrimary);

      final reference = tester.widget<Text>(find.text('— ${_quote.reference}'));
      expect(reference.style?.color, AppColors.textHint);
    });
  });

  testWidgets('quote text stays compact enough for small phones',
      (tester) async {
    // The home screen clips the top of a card that is too tall, so a larger
    // text style cuts off the start of long quotes.
    await tester.pumpWidget(_app(AppTheme.lightTheme()));

    final style = tester.widget<Text>(find.text(_quote.translation)).style!;
    expect(style.fontSize! * style.height!, lessThanOrEqualTo(21));
  });

  group('QuoteCard — dark theme colors', () {
    testWidgets('card surface and shadow adapt to the dark theme',
        (tester) async {
      await tester.pumpWidget(_app(AppTheme.darkTheme()));

      final container = tester.widget<Container>(_cardContainer());
      final decoration = container.decoration as BoxDecoration;

      expect(decoration.color, DarkAppColors.surface);
      expect(decoration.boxShadow!.single.color, DarkAppColors.cardShadow);
      expect(decoration.color, isNot(AppColors.surface),
          reason: 'card must not stay pinned to the light-theme literal '
              'under dark theme');
    });

    testWidgets('text styles adapt to the dark theme', (tester) async {
      await tester.pumpWidget(_app(AppTheme.darkTheme()));

      final text = tester.widget<Text>(find.text(_quote.translation));
      expect(text.style?.color, DarkAppColors.textPrimary);

      final reference = tester.widget<Text>(find.text('— ${_quote.reference}'));
      expect(reference.style?.color, DarkAppColors.textHint);
      expect(reference.style?.color, isNot(AppColors.textHint),
          reason: 'reference text must not stay pinned to the light-theme '
              'literal under dark theme');
    });
  });
}
