import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:citta/theme/adaptive_colors.dart';
import 'package:citta/theme/app_palette.dart';
import 'package:citta/theme/app_theme.dart';

import '../support/contrast.dart';

/// Pumps an empty app with [theme] and returns a context below it.
Future<BuildContext> _pumpContext(WidgetTester tester, ThemeData theme) async {
  late BuildContext captured;
  await tester.pumpWidget(MaterialApp(
    // A fresh key, so each theme applies at once instead of animating from
    // the previously pumped one.
    key: UniqueKey(),
    theme: theme,
    home: Builder(
      builder: (context) {
        captured = context;
        return const SizedBox.shrink();
      },
    ),
  ));
  return captured;
}

/// Every palette in both modes, with the theme the app builds for it.
final _variants = [
  for (final palette in AppPalette.values) ...[
    (
      name: '${palette.name} light',
      palette: palette,
      colors: palette.definition.light,
      theme: AppTheme.lightTheme(palette),
    ),
    (
      name: '${palette.name} dark',
      palette: palette,
      colors: palette.definition.dark,
      theme: AppTheme.darkTheme(palette),
    ),
  ],
];

void main() {
  group('AdaptiveColors', () {
    testWidgets('resolves to light AppColors under the light theme',
        (tester) async {
      late BuildContext capturedContext;

      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.lightTheme(),
        home: Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox.shrink();
          },
        ),
      ));

      expect(capturedContext.isDarkMode, isFalse);
      final colors = capturedContext.adaptiveColors;
      expect(colors.surfaceVariant, AppColors.surfaceVariant);
      expect(colors.textSecondary, AppColors.textSecondary);
      expect(colors.textHint, AppColors.textHint);
      expect(colors.textPrimary, AppColors.textPrimary);
      expect(colors.cardShadow, AppColors.cardShadow);
      expect(colors.accent, AppColors.accent);
    });

    testWidgets('resolves to DarkAppColors under the dark theme',
        (tester) async {
      late BuildContext capturedContext;

      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.darkTheme(),
        home: Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox.shrink();
          },
        ),
      ));

      expect(capturedContext.isDarkMode, isTrue);
      final colors = capturedContext.adaptiveColors;
      expect(colors.surfaceVariant, DarkAppColors.surfaceVariant);
      expect(colors.textSecondary, DarkAppColors.textSecondary);
      expect(colors.textHint, DarkAppColors.textHint);
      expect(colors.textPrimary, DarkAppColors.textPrimary);
      expect(colors.cardShadow, DarkAppColors.cardShadow);
      expect(colors.accent, DarkAppColors.accent);
    });

    // Regression tests (issue #196): adaptiveColors always returned Sage's
    // colors, whichever palette was selected.
    for (final v in _variants) {
      testWidgets('returns the colors of ${v.name}', (tester) async {
        final context = await _pumpContext(tester, v.theme);

        final colors = context.adaptiveColors;
        expect(colors.surfaceVariant, v.colors.surfaceVariant);
        expect(colors.textPrimary, v.colors.textPrimary);
        expect(colors.textSecondary, v.colors.textSecondary);
        expect(colors.textHint, v.colors.textHint);
        expect(colors.cardShadow, v.colors.cardShadow);
        expect(colors.accent, v.colors.accent);
      });

      testWidgets('text and accent are readable in ${v.name}', (tester) async {
        final context = await _pumpContext(tester, v.theme);

        final colors = context.adaptiveColors;
        final surfaces = {
          'surface': v.colors.surface,
          'background': v.colors.background,
          'surfaceVariant': colors.surfaceVariant,
        };
        for (final MapEntry(key: name, value: surface) in surfaces.entries) {
          expect(contrastRatio(colors.textPrimary, surface),
              greaterThanOrEqualTo(4.5),
              reason: 'textPrimary on $name');
          // Sage's shipped colors are frozen, and its light textSecondary is
          // 4.497:1 on surfaceVariant.
          final frozenSage = v.name == 'sage light' && name == 'surfaceVariant';
          expect(contrastRatio(colors.textSecondary, surface),
              greaterThanOrEqualTo(frozenSage ? 4.49 : 4.5),
              reason: 'textSecondary on $name');
        }
        // The accent is only drawn as an icon on a surface-colored card
        // (stats_screen.dart), so the non-text threshold applies (WCAG 1.4.11).
        expect(contrastRatio(colors.accent, v.colors.surface),
            greaterThanOrEqualTo(3.0),
            reason: 'accent icon on surface');
      });
    }

    testWidgets('every palette has its own accent in both modes',
        (tester) async {
      final accents = <Color>{};
      for (final v in _variants) {
        final context = await _pumpContext(tester, v.theme);
        accents.add(context.adaptiveColors.accent);
      }
      expect(accents, hasLength(_variants.length));
    });

    // main.dart rebuilds the theme on every AppState change. Unequal colors
    // would make each rebuild look like a theme change to every open screen.
    testWidgets('are equal for two builds of the same theme', (tester) async {
      for (final dark in [false, true]) {
        ThemeData build(AppPalette palette) =>
            dark ? AppTheme.darkTheme(palette) : AppTheme.lightTheme(palette);

        final first =
            (await _pumpContext(tester, build(AppPalette.ocean))).adaptiveColors;
        final second =
            (await _pumpContext(tester, build(AppPalette.ocean))).adaptiveColors;
        final other =
            (await _pumpContext(tester, build(AppPalette.clay))).adaptiveColors;

        expect(second, first);
        expect(second.hashCode, first.hashCode);
        expect(other, isNot(first));
      }
    });

    testWidgets('falls back to Sage when the app theme is not installed',
        (tester) async {
      final light = await _pumpContext(tester, ThemeData.light());
      expect(light.adaptiveColors.textHint, AppColors.textHint);
      expect(light.adaptiveColors.accent, AppColors.accent);

      final dark = await _pumpContext(tester, ThemeData.dark());
      expect(dark.adaptiveColors.textHint, DarkAppColors.textHint);
      expect(dark.adaptiveColors.accent, DarkAppColors.accent);
    });
  });
}
