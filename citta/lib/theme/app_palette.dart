import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'theme_ornament.dart';

/// The full set of raw colors needed to build one brightness variant
/// (light or dark) of a [AppPaletteDefinition].
class PaletteColors {
  final Color primary;
  final Color onPrimary;
  final Color primaryLight;
  final Color secondary;
  final Color onSecondary;
  final Color tertiary;
  final Color onTertiary;
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color textPrimary;
  final Color textSecondary;

  /// Placeholders, captions and unselected navigation labels. Drawn on
  /// [background], [surface] and [surfaceVariant], so it needs at least 4.5:1
  /// contrast with all three.
  final Color textHint;
  final Color divider;
  final Color error;
  final Color onError;
  final Color cardShadow;

  /// Muted neutral for an icon on [surface], such as the average on the stats
  /// screen. Needs at least 3:1 contrast with [surface].
  final Color accent;

  /// The decoration drawn on the opening screen, the home screen and the
  /// timer, or null for a plain palette.
  final ThemeOrnament? ornament;

  const PaletteColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryLight,
    required this.secondary,
    required this.onSecondary,
    required this.tertiary,
    required this.onTertiary,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.divider,
    required this.error,
    required this.onError,
    required this.cardShadow,
    required this.accent,
    this.ornament,
  });

  ColorScheme toColorScheme(Brightness brightness) {
    return brightness == Brightness.light
        ? ColorScheme.light(
            primary: primary,
            onPrimary: onPrimary,
            secondary: secondary,
            onSecondary: onSecondary,
            tertiary: tertiary,
            onTertiary: onTertiary,
            surface: surface,
            onSurface: textPrimary,
            error: error,
            onError: onError,
          )
        : ColorScheme.dark(
            primary: primary,
            onPrimary: onPrimary,
            secondary: secondary,
            onSecondary: onSecondary,
            tertiary: tertiary,
            onTertiary: onTertiary,
            surface: surface,
            onSurface: textPrimary,
            error: error,
            onError: onError,
          );
  }
}

/// A curated color palette: a light and a dark [PaletteColors] pair
/// that together theme the whole app.
class AppPaletteDefinition {
  final PaletteColors light;
  final PaletteColors dark;

  const AppPaletteDefinition({
    required this.light,
    required this.dark,
  });
}

const _sageLight = PaletteColors(
  primary: AppColors.primary,
  onPrimary: Colors.white,
  primaryLight: AppColors.primaryLight,
  secondary: AppColors.secondary,
  onSecondary: Colors.white,
  tertiary: AppColors.tertiary,
  onTertiary: AppColors.onTertiary,
  background: AppColors.background,
  surface: AppColors.surface,
  surfaceVariant: AppColors.surfaceVariant,
  textPrimary: AppColors.textPrimary,
  textSecondary: AppColors.textSecondary,
  textHint: AppColors.textHint,
  divider: AppColors.divider,
  error: AppColors.error,
  onError: Colors.white,
  cardShadow: AppColors.cardShadow,
  accent: AppColors.accent,
);

const _sageDark = PaletteColors(
  primary: DarkAppColors.primary,
  onPrimary: Colors.black,
  primaryLight: DarkAppColors.primaryLight,
  secondary: DarkAppColors.secondary,
  onSecondary: Colors.black,
  tertiary: DarkAppColors.tertiary,
  onTertiary: DarkAppColors.onTertiary,
  background: DarkAppColors.background,
  surface: DarkAppColors.surface,
  surfaceVariant: DarkAppColors.surfaceVariant,
  textPrimary: DarkAppColors.textPrimary,
  textSecondary: DarkAppColors.textSecondary,
  textHint: DarkAppColors.textHint,
  divider: DarkAppColors.divider,
  error: DarkAppColors.error,
  onError: Colors.black,
  cardShadow: DarkAppColors.cardShadow,
  accent: DarkAppColors.accent,
);

const _oceanLight = PaletteColors(
  primary: Color(0xFF2E6E7E), // Deep teal
  onPrimary: Colors.white,
  primaryLight: Color(0xFF5FA0AF),
  secondary: Color(0xFFB37D33), // Warm amber
  onSecondary: Colors.white,
  tertiary: Color(0xFFE8834A),
  onTertiary: Colors.white,
  background: Color(0xFFF2F7F8),
  surface: Color(0xFFFFFFFF),
  surfaceVariant: Color(0xFFE7EFF1),
  textPrimary: Color(0xFF20302F),
  textSecondary: Color(0xFF5A6E6D),
  textHint: Color(0xFF5F6F6E),
  divider: Color(0xFFDCE6E8),
  error: Color(0xFFB3423F),
  onError: Colors.white,
  cardShadow: Color(0x0F000000),
  accent: Color(0xFF7A8F99),
);

const _oceanDark = PaletteColors(
  primary: Color(0xFF6FB4C2),
  onPrimary: Colors.black,
  primaryLight: Color(0xFF98CBD5),
  secondary: Color(0xFFE0AD6E),
  onSecondary: Colors.black,
  tertiary: Color(0xFFEFA880),
  onTertiary: Colors.black,
  background: Color(0xFF141E1F),
  surface: Color(0xFF203031),
  surfaceVariant: Color(0xFF2A3D3E),
  textPrimary: Color(0xFFE3EDEE),
  textSecondary: Color(0xFFAEC0C1),
  textHint: Color(0xFF97A6A7),
  divider: Color(0xFF3A4F50),
  error: Color(0xFFD98784),
  onError: Colors.black,
  cardShadow: Color(0x30000000),
  accent: Color(0xFFA3B8C0),
);

const _lavenderLight = PaletteColors(
  primary: Color(0xFF6E5B9E), // Muted violet
  onPrimary: Colors.white,
  primaryLight: Color(0xFF9C8CC4),
  secondary: Color(0xFFC46E9C), // Soft rose
  onSecondary: Colors.white,
  tertiary: Color(0xFFE8834A),
  onTertiary: Colors.white,
  background: Color(0xFFF7F4FA),
  surface: Color(0xFFFFFFFF),
  surfaceVariant: Color(0xFFEEE8F5),
  textPrimary: Color(0xFF2A2530),
  textSecondary: Color(0xFF6C6472),
  textHint: Color(0xFF6F6679),
  divider: Color(0xFFE2DAEB),
  error: Color(0xFFB85470),
  onError: Colors.white,
  cardShadow: Color(0x0F000000),
  accent: Color(0xFF94849E),
);

const _lavenderDark = PaletteColors(
  primary: Color(0xFFA391CB),
  onPrimary: Colors.black,
  primaryLight: Color(0xFFBFB1DB),
  secondary: Color(0xFFDD9DBC),
  onSecondary: Colors.black,
  tertiary: Color(0xFFEFA880),
  onTertiary: Colors.black,
  background: Color(0xFF1C1922),
  surface: Color(0xFF2A2632),
  surfaceVariant: Color(0xFF34303E),
  textPrimary: Color(0xFFEAE5F0),
  textSecondary: Color(0xFFB6ADBF),
  textHint: Color(0xFF9E98A5),
  divider: Color(0xFF3F3A4A),
  error: Color(0xFFD9899E),
  onError: Colors.black,
  cardShadow: Color(0x30000000),
  accent: Color(0xFFB7A9C2),
);

const _clayLight = PaletteColors(
  primary: Color(0xFFA6533A), // Burnt clay
  onPrimary: Colors.white,
  primaryLight: Color(0xFFCB8468),
  secondary: Color(0xFF7C8A4E), // Olive
  onSecondary: Colors.white,
  tertiary: Color(0xFFE8834A),
  onTertiary: Colors.white,
  background: Color(0xFFFAF4F0),
  surface: Color(0xFFFFFFFF),
  surfaceVariant: Color(0xFFF1E7DF),
  textPrimary: Color(0xFF302420),
  textSecondary: Color(0xFF725F56),
  textHint: Color(0xFF78655A),
  divider: Color(0xFFEADDD3),
  error: Color(0xFFB03B32),
  onError: Colors.white,
  cardShadow: Color(0x0F000000),
  accent: Color(0xFFA08772),
);

const _clayDark = PaletteColors(
  primary: Color(0xFFD68F73),
  onPrimary: Colors.black,
  primaryLight: Color(0xFFE3AF99),
  secondary: Color(0xFFA6B378),
  onSecondary: Colors.black,
  tertiary: Color(0xFFEFA880),
  onTertiary: Colors.black,
  background: Color(0xFF211815),
  surface: Color(0xFF302422),
  surfaceVariant: Color(0xFF3D2F2A),
  textPrimary: Color(0xFFF1E5DE),
  textSecondary: Color(0xFFC5B2A8),
  textHint: Color(0xFFA8978E),
  divider: Color(0xFF4A3A34),
  error: Color(0xFFDF9088),
  onError: Colors.black,
  cardShadow: Color(0x30000000),
  accent: Color(0xFFC2AB9A),
);

const _slateLight = PaletteColors(
  primary: Color(0xFF4B5D75), // Blue-gray slate
  onPrimary: Colors.white,
  primaryLight: Color(0xFF7C8FA8),
  secondary: Color(0xFFC26955), // Coral
  onSecondary: Colors.white,
  tertiary: Color(0xFFE8834A),
  onTertiary: Colors.white,
  background: Color(0xFFF4F6F8),
  surface: Color(0xFFFFFFFF),
  surfaceVariant: Color(0xFFE7ECF1),
  textPrimary: Color(0xFF23282F),
  textSecondary: Color(0xFF5E6874),
  textHint: Color(0xFF616B77),
  divider: Color(0xFFDDE3E9),
  error: Color(0xFFB2453F),
  onError: Colors.white,
  cardShadow: Color(0x0F000000),
  accent: Color(0xFF868C9E),
);

const _slateDark = PaletteColors(
  primary: Color(0xFF8FA0B6),
  onPrimary: Colors.black,
  primaryLight: Color(0xFFAEBBCB),
  secondary: Color(0xFFDB9585),
  onSecondary: Colors.black,
  tertiary: Color(0xFFEFA880),
  onTertiary: Colors.black,
  background: Color(0xFF181C21),
  surface: Color(0xFF262B32),
  surfaceVariant: Color(0xFF30363E),
  textPrimary: Color(0xFFE7EBEF),
  textSecondary: Color(0xFFAFB8C2),
  textHint: Color(0xFF979FA7),
  divider: Color(0xFF3A414A),
  error: Color(0xFFD98884),
  onError: Colors.black,
  cardShadow: Color(0x30000000),
  accent: Color(0xFFABB0C0),
);

const _amberLight = PaletteColors(
  primary: Color(0xFF8F620F), // Golden amber
  onPrimary: Colors.white,
  primaryLight: Color(0xFFCFA24E),
  secondary: Color(0xFF3F7D74), // Deep teal
  onSecondary: Colors.white,
  tertiary: Color(0xFFE8834A),
  onTertiary: Colors.white,
  background: Color(0xFFFBF6EC),
  surface: Color(0xFFFFFFFF),
  surfaceVariant: Color(0xFFF2E9D4),
  textPrimary: Color(0xFF2E2712),
  textSecondary: Color(0xFF6E6247),
  textHint: Color(0xFF74684B),
  divider: Color(0xFFEBDFBF),
  error: Color(0xFFB2483A),
  onError: Colors.white,
  cardShadow: Color(0x0F000000),
  accent: Color(0xFF9A8B63),
);

const _amberDark = PaletteColors(
  primary: Color(0xFFDBAE55),
  onPrimary: Colors.black,
  primaryLight: Color(0xFFE7C583),
  secondary: Color(0xFF74A79E),
  onSecondary: Colors.black,
  tertiary: Color(0xFFEFA880),
  onTertiary: Colors.black,
  background: Color(0xFF201A0E),
  surface: Color(0xFF2E2818),
  surfaceVariant: Color(0xFF3B331E),
  textPrimary: Color(0xFFF0E7D3),
  textSecondary: Color(0xFFC4B896),
  textHint: Color(0xFFA79B7A),
  divider: Color(0xFF4A3F27),
  error: Color(0xFFDC9084),
  onError: Colors.black,
  cardShadow: Color(0x30000000),
  accent: Color(0xFFC0B389),
);

const _forestLight = PaletteColors(
  primary: Color(0xFF2F6B45), // Deep forest green
  onPrimary: Colors.white,
  primaryLight: Color(0xFF64A177),
  secondary: Color(0xFFA88A2E), // Mustard
  onSecondary: Colors.white,
  tertiary: Color(0xFFE8834A),
  onTertiary: Colors.white,
  background: Color(0xFFF3F7F2),
  surface: Color(0xFFFFFFFF),
  surfaceVariant: Color(0xFFE6EFE5),
  textPrimary: Color(0xFF20291F),
  textSecondary: Color(0xFF57685A),
  textHint: Color(0xFF5D705E),
  divider: Color(0xFFDCE7DA),
  error: Color(0xFFB04A3F),
  onError: Colors.white,
  cardShadow: Color(0x0F000000),
  accent: Color(0xFF7F9080),
);

const _forestDark = PaletteColors(
  primary: Color(0xFF74B489),
  onPrimary: Colors.black,
  primaryLight: Color(0xFF9CCBAA),
  secondary: Color(0xFFCBB264),
  onSecondary: Colors.black,
  tertiary: Color(0xFFEFA880),
  onTertiary: Colors.black,
  background: Color(0xFF161C16),
  surface: Color(0xFF232B22),
  surfaceVariant: Color(0xFF2D372B),
  textPrimary: Color(0xFFE5EDE3),
  textSecondary: Color(0xFFAFBFAE),
  textHint: Color(0xFF91A094),
  divider: Color(0xFF3A463A),
  error: Color(0xFFDA8F85),
  onError: Colors.black,
  cardShadow: Color(0x30000000),
  accent: Color(0xFFA9B8A6),
);

// The decorated themes (issue #197). Their colors are the ones the app's
// author picked for the matching themes of their own blog.

const _hoysalaLight = PaletteColors(
  primary: Color(0xFF2C5546), // Soapstone green
  onPrimary: Colors.white,
  primaryLight: Color(0xFF5F8A78),
  secondary: Color(0xFF7A5A2E),
  onSecondary: Colors.white,
  tertiary: Color(0xFFB5652A),
  onTertiary: Colors.white,
  background: Color(0xFFECEEEA),
  surface: Color(0xFFF6F7F5),
  surfaceVariant: Color(0xFFE1E5DF),
  textPrimary: Color(0xFF1F2723),
  textSecondary: Color(0xFF55615A),
  textHint: Color(0xFF5B6861),
  divider: Color(0xFFC3CBC4),
  error: Color(0xFF9C3B36),
  onError: Colors.white,
  cardShadow: Color(0x0F000000),
  accent: Color(0xFF4B6358),
  ornament: ThemeOrnament(
    style: OrnamentStyle.hoysala,
    color: Color(0xFF4B6358),
  ),
);

const _hoysalaDark = PaletteColors(
  primary: Color(0xFFA5CDB9), // Pale soapstone
  onPrimary: Color(0xFF12201A),
  primaryLight: Color(0xFFC2DECF),
  secondary: Color(0xFFD8B98A),
  onSecondary: Colors.black,
  tertiary: Color(0xFFE9A877),
  onTertiary: Colors.black,
  background: Color(0xFF161B19),
  surface: Color(0xFF222926),
  surfaceVariant: Color(0xFF2C3531),
  textPrimary: Color(0xFFDFE5E0),
  textSecondary: Color(0xFF9AA8A0),
  textHint: Color(0xFF8F9F96),
  divider: Color(0xFF36413C),
  error: Color(0xFFE08D88),
  onError: Colors.black,
  cardShadow: Color(0x30000000),
  accent: Color(0xFF8FAE9F),
  ornament: ThemeOrnament(
    style: OrnamentStyle.hoysala,
    color: Color(0xFF8FAE9F),
  ),
);

const _rangoliLight = PaletteColors(
  primary: Color(0xFF7C2A1A), // Red earth
  onPrimary: Colors.white,
  primaryLight: Color(0xFFB0604E),
  secondary: Color(0xFF8A5A12),
  onSecondary: Colors.white,
  tertiary: Color(0xFFC2571F),
  onTertiary: Colors.white,
  background: Color(0xFFFFFFFF),
  surface: Color(0xFFF7F0EE),
  surfaceVariant: Color(0xFFF0E4E0),
  textPrimary: Color(0xFF2A1C19),
  textSecondary: Color(0xFF6F5A55),
  textHint: Color(0xFF78615C),
  divider: Color(0xFFE4D5D1),
  error: Color(0xFFA8322C),
  onError: Colors.white,
  cardShadow: Color(0x0F000000),
  accent: Color(0xFF7C2A1A),
  ornament: ThemeOrnament(
    style: OrnamentStyle.rangoli,
    color: Color(0xFF7C2A1A),
    header: Color(0xFF7C2A1A),
  ),
);

const _rangoliDark = PaletteColors(
  primary: Color(0xFFF0A48F), // Pale red earth
  onPrimary: Color(0xFF2A100A),
  primaryLight: Color(0xFFF5C1B2),
  secondary: Color(0xFFE3BD74),
  onSecondary: Colors.black,
  tertiary: Color(0xFFF0B07F),
  onTertiary: Colors.black,
  background: Color(0xFF1B1311),
  surface: Color(0xFF2A1E1B),
  surfaceVariant: Color(0xFF352723),
  textPrimary: Color(0xFFEBDFDB),
  textSecondary: Color(0xFFB09C96),
  textHint: Color(0xFFA48D86),
  divider: Color(0xFF453430),
  error: Color(0xFFEF9A94),
  onError: Colors.black,
  cardShadow: Color(0x30000000),
  accent: Color(0xFFF0A48F),
  ornament: ThemeOrnament(
    style: OrnamentStyle.rangoli,
    color: Color(0xFFF0A48F),
    header: Color(0xFF6B2416),
  ),
);

const _ilkalLight = PaletteColors(
  primary: Color(0xFFA3173A), // Sari-border crimson
  onPrimary: Colors.white,
  primaryLight: Color(0xFFC95F79),
  secondary: Color(0xFF39408A),
  onSecondary: Colors.white,
  tertiary: Color(0xFFB85A16),
  onTertiary: Colors.white,
  background: Color(0xFFFCFCFE),
  surface: Color(0xFFEEEFF7),
  surfaceVariant: Color(0xFFE4E6F2),
  textPrimary: Color(0xFF1E2146),
  textSecondary: Color(0xFF5C6083),
  textHint: Color(0xFF606489),
  divider: Color(0xFFD5D7E6),
  error: Color(0xFF8F3A12),
  onError: Colors.white,
  cardShadow: Color(0x0F000000),
  accent: Color(0xFFA3173A),
  ornament: ThemeOrnament(
    style: OrnamentStyle.ilkal,
    color: Color(0xFFA3173A),
    edge: Color(0xFFA3173A),
  ),
);

const _ilkalDark = PaletteColors(
  primary: Color(0xFFFF93A8), // Pale crimson
  onPrimary: Color(0xFF33060F),
  primaryLight: Color(0xFFFFB8C5),
  secondary: Color(0xFFA9B1F5),
  onSecondary: Colors.black,
  tertiary: Color(0xFFF0B37E),
  onTertiary: Colors.black,
  background: Color(0xFF14162B),
  surface: Color(0xFF20233F),
  surfaceVariant: Color(0xFF2A2E52),
  textPrimary: Color(0xFFDFE1F2),
  textSecondary: Color(0xFF9FA3C6),
  textHint: Color(0xFF9297BE),
  divider: Color(0xFF353A60),
  error: Color(0xFFF2A27C),
  onError: Colors.black,
  cardShadow: Color(0x30000000),
  accent: Color(0xFFFF93A8),
  ornament: ThemeOrnament(
    style: OrnamentStyle.ilkal,
    color: Color(0xFFFF93A8),
    edge: Color(0xFFB8244A),
  ),
);

/// The set of curated, named color palettes the app can be themed with.
///
/// [sage] is the app's original palette; the next six laid the groundwork
/// for user-selectable theming (see issues #18-#20). [hoysala], the default
/// for new installs, [rangoli] and [ilkal] also come with decoration: see
/// [PaletteColors.ornament].
///
/// The names are stored in users' configs, so never rename one.
enum AppPalette {
  sage,
  ocean,
  lavender,
  clay,
  slate,
  amber,
  forest,
  hoysala,
  rangoli,
  ilkal;

  AppPaletteDefinition get definition => switch (this) {
        AppPalette.sage => const AppPaletteDefinition(
            light: _sageLight,
            dark: _sageDark,
          ),
        AppPalette.ocean => const AppPaletteDefinition(
            light: _oceanLight,
            dark: _oceanDark,
          ),
        AppPalette.lavender => const AppPaletteDefinition(
            light: _lavenderLight,
            dark: _lavenderDark,
          ),
        AppPalette.clay => const AppPaletteDefinition(
            light: _clayLight,
            dark: _clayDark,
          ),
        AppPalette.slate => const AppPaletteDefinition(
            light: _slateLight,
            dark: _slateDark,
          ),
        AppPalette.amber => const AppPaletteDefinition(
            light: _amberLight,
            dark: _amberDark,
          ),
        AppPalette.forest => const AppPaletteDefinition(
            light: _forestLight,
            dark: _forestDark,
          ),
        AppPalette.hoysala => const AppPaletteDefinition(
            light: _hoysalaLight,
            dark: _hoysalaDark,
          ),
        AppPalette.rangoli => const AppPaletteDefinition(
            light: _rangoliLight,
            dark: _rangoliDark,
          ),
        AppPalette.ilkal => const AppPaletteDefinition(
            light: _ilkalLight,
            dark: _ilkalDark,
          ),
      };
}

/// Converts between [AppPalette] and the plain string id stored in
/// [ConfigModel.colorPalette] (kept a string there so the model layer
/// doesn't depend on this theme layer — see that field's doc comment).
/// Mirrors the `toStorageString`/`fromStorageString` shape used by
/// [AppThemeModeStorage] and `AppLanguageStorage`.
extension AppPaletteStorage on AppPalette {
  String toStorageString() => name;

  /// An unknown id (for example from a newer release) falls back to Sage, the
  /// original look, not to the decorated default for new installs.
  static AppPalette fromStorageString(
    String? value, {
    AppPalette fallback = AppPalette.sage,
  }) {
    for (final palette in AppPalette.values) {
      if (palette.name == value) return palette;
    }
    return fallback;
  }
}
