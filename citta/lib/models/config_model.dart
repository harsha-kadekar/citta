// Private sentinel type used by ConfigModel.copyWith to distinguish "caller
// passed null explicitly" (clear the field) from "caller omitted the argument"
// (keep the existing value).  A named private class makes the sentinel
// unforgeable from outside this library — unlike `const Object()`, external
// code cannot construct a `_Unset` and accidentally trigger the sentinel path.
import 'package:flutter/foundation.dart' show listEquals;
import 'timer_mode.dart';
import 'app_theme_mode.dart';
import 'app_language.dart';
import 'audio_source.dart';

class _Unset {
  const _Unset();
}

const _unset = _Unset();

class ConfigModel {
  static const TimerMode defaultTimerMode = TimerMode.countdown;
  static const int defaultCountdownDuration = 900;
  static const AudioSource defaultBellStart =
      AudioSource.bundled('bright_tibetan_bell');
  static const AudioSource defaultBellEnd = AudioSource.bundled('bell_meditation');
  static const AudioSource defaultBellInterval = AudioSource.bundled('singing_bell');
  static const int defaultIntervalDuration = 300;
  static const bool defaultIntervalEnabled = false;
  static const bool defaultCalendarViewEnabled = false;
  static const AppThemeMode defaultThemeMode = AppThemeMode.system;
  static const AppLanguage defaultLanguage = AppLanguage.system;
  static const bool defaultHasCompletedLanguageSelection = false;
  static const bool defaultHasCompletedFirstTimeSetup = false;
  // The palette a fresh install starts with: AppPalette.hoysala
  // (lib/theme/app_palette.dart). Stored as a plain string id rather than
  // the AppPalette enum so this model layer doesn't depend on the theme
  // layer; resolving the id to a palette is the UI's job (see issue #19).
  static const String defaultColorPalette = 'hoysala';
  // The palette for existing data that doesn't name one: AppPalette.sage, the
  // app's only look before palettes existed. Kept apart from
  // defaultColorPalette so changing the default for new installs never
  // changes an existing user's look (issue #200).
  static const String legacyColorPalette = 'sage';
  static const List<String> defaultTags = ['calm', 'restless', 'deep', 'distracted'];
  // Ids of the bundled quote sources enabled for selection. Each must equal
  // a `source` value in assets/data/quotes.json (enforced by
  // test/assets/quotes_data_test.dart) — QuoteService filters bundled
  // quotes by exact match, so a mismatched id hides that whole source.
  static const List<String> defaultQuoteSources = [
    'subhashita',
    'yoga_sutras',
    'bhagavad_gita',
    'upanishads',
    'ramayana',
    'mahabharata',
  ];

  // Quote source ids used by configs saved before issue #139, mapped to the
  // ids quotes.json actually uses. Applied by fromJson so existing
  // config.json files and older exports keep every source they had enabled.
  static const Map<String, String> legacyQuoteSourceIds = {
    'yoga_sutra': 'yoga_sutras',
    'upanishad': 'upanishads',
  };

  /// Rewrites legacy ids in a decoded `quoteSources` list to their current
  /// form, dropping any duplicates this creates while keeping first-seen
  /// order. Returns null (meaning "use the defaults") when [sources] is null.
  static List<String>? _migrateQuoteSources(List<dynamic>? sources) => sources
      ?.map((e) => e as String)
      .map((id) => legacyQuoteSourceIds[id] ?? id)
      .toSet()
      .toList();

  final TimerMode timerMode;
  final int countdownDuration; // seconds
  final AudioSource bellStart;
  final AudioSource bellEnd;
  final AudioSource bellInterval;
  final int intervalDuration; // seconds
  final bool intervalEnabled;
  final AudioSource? backgroundMusic;
  final bool calendarViewEnabled;
  final List<String> tags;
  final List<String> quoteSources;
  final String? userName;
  final AppThemeMode themeMode;
  final AppLanguage language;
  final String colorPalette;
  // Distinguishes "never asked" from "user explicitly chose System Default"
  // for the first-launch language picker (issue #57) — `language ==
  // AppLanguage.system` alone can't tell those apart.
  final bool hasCompletedLanguageSelection;
  // Guards the combined first-time setup screen (name, theme, encryption
  // opt-in — issue #59), shown once after the language picker. Kept
  // separate from userName being non-null so leaving the name field blank
  // still counts as completing setup rather than being asked again forever.
  final bool hasCompletedFirstTimeSetup;

  // Wraps caller-supplied lists as unmodifiable so external mutations cannot
  // corrupt stored state. Equality (see ==/hashCode below) compares tags and
  // quoteSources by content, so rebuild-avoidance in selectors no longer
  // depends on reusing a particular list reference here.
  ConfigModel({
    this.timerMode = defaultTimerMode,
    this.countdownDuration = defaultCountdownDuration,
    this.bellStart = defaultBellStart,
    this.bellEnd = defaultBellEnd,
    this.bellInterval = defaultBellInterval,
    this.intervalDuration = defaultIntervalDuration,
    this.intervalEnabled = defaultIntervalEnabled,
    this.backgroundMusic,
    this.calendarViewEnabled = defaultCalendarViewEnabled,
    this.userName,
    this.themeMode = defaultThemeMode,
    this.language = defaultLanguage,
    this.colorPalette = defaultColorPalette,
    this.hasCompletedLanguageSelection = defaultHasCompletedLanguageSelection,
    this.hasCompletedFirstTimeSetup = defaultHasCompletedFirstTimeSetup,
    List<String>? tags,
    List<String>? quoteSources,
  })  : tags = List.unmodifiable(tags ?? defaultTags),
        quoteSources = List.unmodifiable(quoteSources ?? defaultQuoteSources);

  factory ConfigModel.fromJson(Map<String, dynamic> json) {
    final bellStartJson = json['bellStart'] as String?;
    final bellEndJson = json['bellEnd'] as String?;
    final bellIntervalJson = json['bellInterval'] as String?;
    final backgroundMusicJson = json['backgroundMusic'] as String?;
    return ConfigModel(
      timerMode: TimerModeStorage.fromStorageString(json['timerMode'] as String?,
          fallback: defaultTimerMode),
      countdownDuration: json['countdownDuration'] as int? ?? defaultCountdownDuration,
      bellStart: bellStartJson != null
          ? AudioSource.fromStorageString(bellStartJson)
          : defaultBellStart,
      bellEnd: bellEndJson != null
          ? AudioSource.fromStorageString(bellEndJson)
          : defaultBellEnd,
      bellInterval: bellIntervalJson != null
          ? AudioSource.fromStorageString(bellIntervalJson)
          : defaultBellInterval,
      intervalDuration: json['intervalDuration'] as int? ?? defaultIntervalDuration,
      intervalEnabled: json['intervalEnabled'] as bool? ?? defaultIntervalEnabled,
      backgroundMusic: backgroundMusicJson != null
          ? AudioSource.fromStorageString(backgroundMusicJson,
              allowBundled: false, allowRawPath: true)
          : null,
      calendarViewEnabled: json['calendarViewEnabled'] as bool? ?? defaultCalendarViewEnabled,
      userName: json['userName'] as String?,
      themeMode: AppThemeModeStorage.fromStorageString(json['themeMode'] as String?,
          fallback: defaultThemeMode),
      language: AppLanguageStorage.fromStorageString(json['language'] as String?,
          fallback: defaultLanguage),
      colorPalette: json['colorPalette'] as String? ?? legacyColorPalette,
      // Absent (not merely false) means this JSON was decoded from a real
      // config.json/import predating this field — a genuinely fresh
      // install never reaches fromJson (see StorageService.loadConfig,
      // which returns a bare ConfigModel() when no file exists yet), so an
      // absent key here always means an already-onboarded user, not a new
      // one. Defaulting it to false here would show the language picker
      // again to every existing user on their first launch after upgrade.
      hasCompletedLanguageSelection:
          json['hasCompletedLanguageSelection'] as bool? ?? true,
      // Same absent-means-already-onboarded reasoning as
      // hasCompletedLanguageSelection above (see its comment) — applies here
      // too since this field, like that one, postdates config.json for any
      // real pre-existing install.
      hasCompletedFirstTimeSetup:
          json['hasCompletedFirstTimeSetup'] as bool? ?? true,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
      quoteSources:
          _migrateQuoteSources(json['quoteSources'] as List<dynamic>?),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timerMode': timerMode.toStorageString(),
      'countdownDuration': countdownDuration,
      'bellStart': bellStart.toStorageString(),
      'bellEnd': bellEnd.toStorageString(),
      'bellInterval': bellInterval.toStorageString(),
      'intervalDuration': intervalDuration,
      'intervalEnabled': intervalEnabled,
      'backgroundMusic': backgroundMusic?.toStorageString(),
      'calendarViewEnabled': calendarViewEnabled,
      'userName': userName,
      'themeMode': themeMode.toStorageString(),
      'language': language.toStorageString(),
      'colorPalette': colorPalette,
      'hasCompletedLanguageSelection': hasCompletedLanguageSelection,
      'hasCompletedFirstTimeSetup': hasCompletedFirstTimeSetup,
      'tags': tags,
      'quoteSources': quoteSources,
    };
  }

  ConfigModel copyWith({
    TimerMode? timerMode,
    int? countdownDuration,
    AudioSource? bellStart,
    AudioSource? bellEnd,
    AudioSource? bellInterval,
    int? intervalDuration,
    bool? intervalEnabled,
    // Use Object? + _unset sentinel so callers can pass null to clear these
    // nullable fields.  AudioSource? would make null indistinguishable from
    // "omitted".
    Object? backgroundMusic = _unset,
    bool? calendarViewEnabled,
    Object? userName = _unset,
    AppThemeMode? themeMode,
    AppLanguage? language,
    String? colorPalette,
    bool? hasCompletedLanguageSelection,
    bool? hasCompletedFirstTimeSetup,
    List<String>? tags,
    List<String>? quoteSources,
  }) {
    assert(
      identical(backgroundMusic, _unset) ||
          backgroundMusic == null ||
          backgroundMusic is AudioSource,
      'backgroundMusic must be AudioSource or null',
    );
    assert(
      identical(userName, _unset) || userName == null || userName is String,
      'userName must be String or null',
    );
    return ConfigModel(
      timerMode: timerMode ?? this.timerMode,
      countdownDuration: countdownDuration ?? this.countdownDuration,
      bellStart: bellStart ?? this.bellStart,
      bellEnd: bellEnd ?? this.bellEnd,
      bellInterval: bellInterval ?? this.bellInterval,
      intervalDuration: intervalDuration ?? this.intervalDuration,
      intervalEnabled: intervalEnabled ?? this.intervalEnabled,
      backgroundMusic: identical(backgroundMusic, _unset)
          ? this.backgroundMusic
          : backgroundMusic as AudioSource?,
      calendarViewEnabled: calendarViewEnabled ?? this.calendarViewEnabled,
      userName: identical(userName, _unset)
          ? this.userName
          : userName as String?,
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      colorPalette: colorPalette ?? this.colorPalette,
      hasCompletedLanguageSelection:
          hasCompletedLanguageSelection ?? this.hasCompletedLanguageSelection,
      hasCompletedFirstTimeSetup:
          hasCompletedFirstTimeSetup ?? this.hasCompletedFirstTimeSetup,
      tags: tags ?? this.tags,
      quoteSources: quoteSources ?? this.quoteSources,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConfigModel &&
          runtimeType == other.runtimeType &&
          timerMode == other.timerMode &&
          countdownDuration == other.countdownDuration &&
          bellStart == other.bellStart &&
          bellEnd == other.bellEnd &&
          bellInterval == other.bellInterval &&
          intervalDuration == other.intervalDuration &&
          intervalEnabled == other.intervalEnabled &&
          backgroundMusic == other.backgroundMusic &&
          calendarViewEnabled == other.calendarViewEnabled &&
          userName == other.userName &&
          themeMode == other.themeMode &&
          language == other.language &&
          colorPalette == other.colorPalette &&
          hasCompletedLanguageSelection == other.hasCompletedLanguageSelection &&
          hasCompletedFirstTimeSetup == other.hasCompletedFirstTimeSetup &&
          listEquals(tags, other.tags) &&
          listEquals(quoteSources, other.quoteSources);

  @override
  int get hashCode => Object.hash(
        timerMode,
        countdownDuration,
        bellStart,
        bellEnd,
        bellInterval,
        intervalDuration,
        intervalEnabled,
        backgroundMusic,
        calendarViewEnabled,
        userName,
        themeMode,
        language,
        colorPalette,
        hasCompletedLanguageSelection,
        hasCompletedFirstTimeSetup,
        Object.hashAll(tags),
        Object.hashAll(quoteSources),
      );

  /// Returns a copy with device-local audio paths replaced by bundled defaults.
  /// Call this whenever loading config from an external source (import, sync,
  /// QR restore) that may contain file paths from a different device.
  ConfigModel sanitizeForDevice() => copyWith(
        bellStart: bellStart.isCustom ? defaultBellStart : bellStart,
        bellEnd: bellEnd.isCustom ? defaultBellEnd : bellEnd,
        bellInterval: bellInterval.isCustom ? defaultBellInterval : bellInterval,
        backgroundMusic: null,
      );
}
