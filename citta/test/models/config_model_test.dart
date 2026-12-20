import 'package:flutter_test/flutter_test.dart';
import 'package:citta/models/config_model.dart';
import 'package:citta/models/timer_mode.dart';
import 'package:citta/models/app_theme_mode.dart';
import 'package:citta/models/app_language.dart';
import 'package:citta/models/audio_source.dart';

void main() {
  group('ConfigModel copyWith produces value-equal results', () {
    test('copyWith with an unrelated field change is still == in tags/quoteSources content', () {
      final config = ConfigModel(tags: ['calm', 'deep']);
      final updated = config.copyWith(calendarViewEnabled: true);
      expect(
        updated.tags,
        equals(config.tags),
        reason: 'unrelated copyWith calls must not alter tags content',
      );
    });

    test('copyWith with an unrelated field change leaves the whole config unequal '
        'only in the changed field', () {
      final config = ConfigModel();
      final updated = config.copyWith(themeMode: AppThemeMode.light);
      expect(updated == config, isFalse,
          reason: 'themeMode differs, so the configs must not be value-equal');
      expect(updated.quoteSources, equals(config.quoteSources));
    });

    test('copyWith replaces tags content when tags explicitly provided', () {
      final config = ConfigModel(tags: ['calm']);
      final newTags = ['calm', 'deep'];
      final updated = config.copyWith(tags: newTags);
      expect(updated.tags, equals(['calm', 'deep']));
      expect(updated == config, isFalse,
          reason: 'tags content changed, so the configs must not be value-equal');
    });
  });

  group('ConfigModel.copyWith nullable field clearing', () {
    test('copyWith(backgroundMusic: null) clears an existing value', () {
      final config =
          ConfigModel(backgroundMusic: const AudioSource.custom('/music/track.mp3'));
      final updated = config.copyWith(backgroundMusic: null);
      expect(updated.backgroundMusic, isNull,
          reason: 'passing null to a nullable copyWith field must clear it, '
              'not keep the old value via ??');
    });

    test('copyWith() without backgroundMusic preserves existing value', () {
      final config =
          ConfigModel(backgroundMusic: const AudioSource.custom('/music/track.mp3'));
      final updated = config.copyWith(calendarViewEnabled: true);
      expect(updated.backgroundMusic, equals(const AudioSource.custom('/music/track.mp3')));
    });

    test('copyWith(userName: null) clears an existing value', () {
      final config = ConfigModel(userName: 'Alice');
      final updated = config.copyWith(userName: null);
      expect(updated.userName, isNull,
          reason: 'passing null to userName must clear it');
    });

    test('copyWith() without userName preserves existing value', () {
      final config = ConfigModel(userName: 'Alice');
      final updated = config.copyWith(calendarViewEnabled: true);
      expect(updated.userName, equals('Alice'));
    });
  });

  group('ConfigModel.copyWith colorPalette', () {
    test('copyWith(colorPalette: ...) updates the value', () {
      final config = ConfigModel(colorPalette: 'sage');
      final updated = config.copyWith(colorPalette: 'forest');
      expect(updated.colorPalette, equals('forest'));
    });

    test('copyWith() without colorPalette preserves existing value', () {
      final config = ConfigModel(colorPalette: 'clay');
      final updated = config.copyWith(calendarViewEnabled: true);
      expect(updated.colorPalette, equals('clay'));
    });
  });

  group('ConfigModel list immutability', () {
    test('tags list is unmodifiable after construction — add throws', () {
      final config = ConfigModel(tags: ['calm']);
      expect(
        () => config.tags.add('deep'),
        throwsUnsupportedError,
        reason: 'tags must be unmodifiable so callers cannot bypass copyWith',
      );
    });

    test('tags list is unmodifiable after construction — remove throws', () {
      final config = ConfigModel(tags: ['calm', 'deep']);
      expect(
        () => config.tags.remove('calm'),
        throwsUnsupportedError,
      );
    });

    test('quoteSources list is unmodifiable after construction — add throws', () {
      final config = ConfigModel();
      expect(
        () => config.quoteSources.add('new_source'),
        throwsUnsupportedError,
        reason: 'quoteSources must be unmodifiable so callers cannot bypass copyWith',
      );
    });

    test('tags list from copyWith is unmodifiable — add throws', () {
      final config = ConfigModel(tags: ['calm']);
      final updated = config.copyWith(tags: ['calm', 'deep']);
      expect(
        () => updated.tags.add('extra'),
        throwsUnsupportedError,
        reason: 'tags returned by copyWith must also be unmodifiable',
      );
    });

    test('quoteSources list from copyWith is unmodifiable — add throws', () {
      final config = ConfigModel();
      final updated = config.copyWith(quoteSources: ['subhashita']);
      expect(
        () => updated.quoteSources.add('extra'),
        throwsUnsupportedError,
      );
    });
  });

  group('ConfigModel value equality', () {
    test('two default ConfigModel() instances are == even though not identical', () {
      final a = ConfigModel();
      final b = ConfigModel();
      expect(identical(a, b), isFalse);
      expect(a == b, isTrue,
          reason: 'proper value semantics must not depend on reference identity');
      expect(a.hashCode, equals(b.hashCode));
    });

    test('two configs with same tags content but different list instances are ==', () {
      final a = ConfigModel(tags: ['calm', 'deep']);
      final b = ConfigModel(tags: ['calm', 'deep']);
      expect(identical(a.tags, b.tags), isFalse);
      expect(a == b, isTrue,
          reason: 'tags equality must be content-based (listEquals), not reference-based');
      expect(a.hashCode, equals(b.hashCode));
    });

    test('configs differing only in tags content are not ==', () {
      final a = ConfigModel(tags: ['calm']);
      final b = ConfigModel(tags: ['calm', 'deep']);
      expect(a == b, isFalse);
    });

    test('configs differing only in quoteSources content are not ==', () {
      final a = ConfigModel(quoteSources: ['subhashita']);
      final b = ConfigModel(quoteSources: ['subhashita', 'yoga_sutras']);
      expect(a == b, isFalse);
    });

    test('configs differing only in themeMode are not ==', () {
      final a = ConfigModel(themeMode: AppThemeMode.dark);
      final b = ConfigModel(themeMode: AppThemeMode.light);
      expect(a == b, isFalse);
    });

    test('configs differing only in userName are not ==', () {
      final a = ConfigModel(userName: 'Alice');
      final b = ConfigModel(userName: 'Bob');
      expect(a == b, isFalse);
    });

    test('configs differing only in backgroundMusic are not ==', () {
      final a = ConfigModel();
      final b = ConfigModel(backgroundMusic: const AudioSource.custom('/music/a.mp3'));
      expect(a == b, isFalse);
    });

    test('configs differing only in timerMode are not ==', () {
      final a = ConfigModel(timerMode: TimerMode.countdown);
      final b = ConfigModel(timerMode: TimerMode.stopwatch);
      expect(a == b, isFalse);
    });

    test('configs differing only in countdownDuration are not ==', () {
      final a = ConfigModel(countdownDuration: 300);
      final b = ConfigModel(countdownDuration: 600);
      expect(a == b, isFalse);
    });

    test('configs differing only in bellStart are not ==', () {
      final a = ConfigModel(bellStart: const AudioSource.bundled('bright_tibetan_bell'));
      final b = ConfigModel(bellStart: const AudioSource.bundled('singing_bell'));
      expect(a == b, isFalse);
    });

    test('configs differing only in bellEnd are not ==', () {
      final a = ConfigModel(bellEnd: const AudioSource.bundled('bell_meditation'));
      final b = ConfigModel(bellEnd: const AudioSource.bundled('singing_bell'));
      expect(a == b, isFalse);
    });

    test('configs differing only in bellInterval are not ==', () {
      final a = ConfigModel(bellInterval: const AudioSource.bundled('singing_bell'));
      final b = ConfigModel(bellInterval: AudioSource.none);
      expect(a == b, isFalse);
    });

    test('configs differing only in intervalDuration are not ==', () {
      final a = ConfigModel(intervalDuration: 300);
      final b = ConfigModel(intervalDuration: 600);
      expect(a == b, isFalse);
    });

    test('configs differing only in intervalEnabled are not ==', () {
      final a = ConfigModel(intervalEnabled: false);
      final b = ConfigModel(intervalEnabled: true);
      expect(a == b, isFalse);
    });

    test('configs differing only in calendarViewEnabled are not ==', () {
      final a = ConfigModel(calendarViewEnabled: false);
      final b = ConfigModel(calendarViewEnabled: true);
      expect(a == b, isFalse);
    });

    test('configs differing only in language are not ==', () {
      final a = ConfigModel(language: AppLanguage.system);
      final b = ConfigModel(language: AppLanguage.english);
      expect(a == b, isFalse);
    });

    test('configs differing only in hasCompletedLanguageSelection are not ==', () {
      final a = ConfigModel(hasCompletedLanguageSelection: false);
      final b = ConfigModel(hasCompletedLanguageSelection: true);
      expect(a == b, isFalse);
    });

    test('configs differing only in hasCompletedFirstTimeSetup are not ==', () {
      final a = ConfigModel(hasCompletedFirstTimeSetup: false);
      final b = ConfigModel(hasCompletedFirstTimeSetup: true);
      expect(a == b, isFalse);
    });

    test('configs differing only in colorPalette are not ==', () {
      final a = ConfigModel(colorPalette: 'sage');
      final b = ConfigModel(colorPalette: 'ocean');
      expect(a == b, isFalse);
    });

    test('ConfigModel.fromJson with no tags key produces a config == to the default', () {
      // hasCompletedLanguageSelection, hasCompletedFirstTimeSetup and
      // colorPalette are seeded explicitly here because an absent key means
      // something different for those fields specifically (see the fromJson
      // tests below) — this test is about tags.
      final config = ConfigModel.fromJson(<String, dynamic>{
        'colorPalette': ConfigModel.defaultColorPalette,
        'hasCompletedLanguageSelection': false,
        'hasCompletedFirstTimeSetup': false,
      });
      expect(config == ConfigModel(), isTrue,
          reason: 'value equality, not reference reuse, is what keeps repeated '
              'loadConfig() calls from looking like a change');
    });

    test('copyWith producing the same values as the original is == to the original', () {
      final config = ConfigModel(tags: ['calm', 'deep']);
      final updated = config.copyWith(tags: ['calm', 'deep']);
      expect(identical(config, updated), isFalse);
      expect(config == updated, isTrue);
    });
  });

  group('ConfigModel.sanitizeForDevice', () {
    test('replaces a custom bellStart with the default', () {
      final config = ConfigModel(bellStart: const AudioSource.custom('/storage/bell.mp3'));
      final sanitized = config.sanitizeForDevice();
      expect(sanitized.bellStart, ConfigModel.defaultBellStart);
    });

    test('replaces a custom bellEnd with the default', () {
      final config = ConfigModel(bellEnd: const AudioSource.custom('/storage/bell.mp3'));
      final sanitized = config.sanitizeForDevice();
      expect(sanitized.bellEnd, ConfigModel.defaultBellEnd);
    });

    test('replaces a custom bellInterval with the default', () {
      final config = ConfigModel(bellInterval: const AudioSource.custom('/storage/bell.mp3'));
      final sanitized = config.sanitizeForDevice();
      expect(sanitized.bellInterval, ConfigModel.defaultBellInterval);
    });

    test('preserves bundled bell sources unchanged', () {
      final config = ConfigModel(
        bellStart: const AudioSource.bundled('bright_tibetan_bell'),
        bellEnd: const AudioSource.bundled('bell_meditation'),
        bellInterval: const AudioSource.bundled('singing_bell'),
      );
      final sanitized = config.sanitizeForDevice();
      expect(sanitized.bellStart, const AudioSource.bundled('bright_tibetan_bell'));
      expect(sanitized.bellEnd, const AudioSource.bundled('bell_meditation'));
      expect(sanitized.bellInterval, const AudioSource.bundled('singing_bell'));
    });

    test('always clears backgroundMusic regardless of value', () {
      final config =
          ConfigModel(backgroundMusic: const AudioSource.custom('/storage/music.mp3'));
      final sanitized = config.sanitizeForDevice();
      expect(sanitized.backgroundMusic, isNull,
          reason: 'file paths from a different device are never valid here');
    });

    test('clears backgroundMusic even when already null', () {
      final config = ConfigModel();
      final sanitized = config.sanitizeForDevice();
      expect(sanitized.backgroundMusic, isNull);
    });

    test('preserves all non-audio fields unchanged', () {
      final config = ConfigModel(
        timerMode: TimerMode.stopwatch,
        countdownDuration: 600,
        userName: 'Alice',
        themeMode: AppThemeMode.light,
        language: AppLanguage.kannada,
        tags: ['calm', 'deep'],
        calendarViewEnabled: true,
      );
      final sanitized = config.sanitizeForDevice();
      expect(sanitized.timerMode, TimerMode.stopwatch);
      expect(sanitized.countdownDuration, 600);
      expect(sanitized.userName, 'Alice');
      expect(sanitized.themeMode, AppThemeMode.light);
      expect(sanitized.language, AppLanguage.kannada);
      expect(sanitized.tags, ['calm', 'deep']);
      expect(sanitized.calendarViewEnabled, isTrue);
    });
  });

  group('ConfigModel default values', () {
    test('default timerMode is TimerMode.countdown', () {
      expect(ConfigModel().timerMode, equals(TimerMode.countdown));
    });

    test('default themeMode is AppThemeMode.system', () {
      expect(ConfigModel().themeMode, equals(AppThemeMode.system));
    });

    test('default language is AppLanguage.system', () {
      expect(ConfigModel().language, equals(AppLanguage.system));
    });

    test('default hasCompletedLanguageSelection is false', () {
      expect(ConfigModel().hasCompletedLanguageSelection, isFalse);
    });

    test('default hasCompletedFirstTimeSetup is false', () {
      expect(ConfigModel().hasCompletedFirstTimeSetup, isFalse);
    });

    // Issue #200: a bare ConfigModel() is what a fresh install starts from.
    test('default colorPalette is Hoysala', () {
      expect(ConfigModel().colorPalette, equals('hoysala'));
      expect(ConfigModel().colorPalette, equals(ConfigModel.defaultColorPalette));
    });
  });

  group('ConfigModel enum fields — JSON round trip', () {
    test('timerMode toJson/fromJson round-trips for every value', () {
      for (final mode in TimerMode.values) {
        final config = ConfigModel(timerMode: mode);
        final restored = ConfigModel.fromJson(config.toJson());
        expect(restored.timerMode, equals(mode));
      }
    });

    test('themeMode toJson/fromJson round-trips for every value', () {
      for (final mode in AppThemeMode.values) {
        final config = ConfigModel(themeMode: mode);
        final restored = ConfigModel.fromJson(config.toJson());
        expect(restored.themeMode, equals(mode));
      }
    });

    test('language toJson/fromJson round-trips for every value', () {
      for (final lang in AppLanguage.values) {
        final config = ConfigModel(language: lang);
        final restored = ConfigModel.fromJson(config.toJson());
        expect(restored.language, equals(lang));
      }
    });

    test('hasCompletedLanguageSelection toJson/fromJson round-trips (true)', () {
      final config = ConfigModel(hasCompletedLanguageSelection: true);
      final restored = ConfigModel.fromJson(config.toJson());
      expect(restored.hasCompletedLanguageSelection, isTrue);
    });

    test('hasCompletedLanguageSelection toJson/fromJson round-trips (explicit false)',
        () {
      final config = ConfigModel(hasCompletedLanguageSelection: false);
      final restored = ConfigModel.fromJson(config.toJson());
      expect(restored.hasCompletedLanguageSelection, isFalse,
          reason: 'an explicit false in the JSON must not be coerced to '
              'true just because it is falsy');
    });

    test(
        'fromJson defaults hasCompletedLanguageSelection to true when the key '
        'is absent, since a decoded config.json only exists for a config '
        'that predates this field (a true fresh install never reaches '
        'fromJson — see StorageService.loadConfig)', () {
      final config = ConfigModel.fromJson(<String, dynamic>{});
      expect(config.hasCompletedLanguageSelection, isTrue);
    });

    test('hasCompletedFirstTimeSetup toJson/fromJson round-trips (true)', () {
      final config = ConfigModel(hasCompletedFirstTimeSetup: true);
      final restored = ConfigModel.fromJson(config.toJson());
      expect(restored.hasCompletedFirstTimeSetup, isTrue);
    });

    test('hasCompletedFirstTimeSetup toJson/fromJson round-trips (explicit false)',
        () {
      final config = ConfigModel(hasCompletedFirstTimeSetup: false);
      final restored = ConfigModel.fromJson(config.toJson());
      expect(restored.hasCompletedFirstTimeSetup, isFalse,
          reason: 'an explicit false in the JSON must not be coerced to '
              'true just because it is falsy');
    });

    test(
        'fromJson defaults hasCompletedFirstTimeSetup to true when the key '
        'is absent, since a decoded config.json only exists for a config '
        'that predates this field (a true fresh install never reaches '
        'fromJson — see StorageService.loadConfig)', () {
      final config = ConfigModel.fromJson(<String, dynamic>{});
      expect(config.hasCompletedFirstTimeSetup, isTrue);
    });

    test('bellStart/bellEnd/bellInterval round-trip for bundled and custom sources',
        () {
      final config = ConfigModel(
        bellStart: const AudioSource.bundled('bright_tibetan_bell'),
        bellEnd: const AudioSource.custom('/storage/bell.mp3'),
        bellInterval: AudioSource.none,
      );
      final restored = ConfigModel.fromJson(config.toJson());
      expect(restored.bellStart, const AudioSource.bundled('bright_tibetan_bell'));
      expect(restored.bellEnd, const AudioSource.custom('/storage/bell.mp3'));
      expect(restored.bellInterval, AudioSource.none);
    });

    test('backgroundMusic round-trips when set and stays null when unset', () {
      final withMusic =
          ConfigModel(backgroundMusic: const AudioSource.custom('/music/track.mp3'));
      expect(ConfigModel.fromJson(withMusic.toJson()).backgroundMusic,
          const AudioSource.custom('/music/track.mp3'));

      final withoutMusic = ConfigModel();
      expect(ConfigModel.fromJson(withoutMusic.toJson()).backgroundMusic, isNull);
    });

    test('colorPalette toJson/fromJson round-trips a non-default value', () {
      final config = ConfigModel(colorPalette: 'ocean');
      final restored = ConfigModel.fromJson(config.toJson());
      expect(restored.colorPalette, equals('ocean'));
    });

    // Issue #200: JSON without a palette predates palettes, when Sage was the
    // only look. It must not pick up the default for new installs.
    test('fromJson keeps Sage when colorPalette is absent or null', () {
      expect(ConfigModel.fromJson(<String, dynamic>{}).colorPalette, 'sage');
      expect(ConfigModel.fromJson({'colorPalette': null}).colorPalette, 'sage');
    });

    test('fromJson keeps a saved Sage palette', () {
      final restored =
          ConfigModel.fromJson(ConfigModel(colorPalette: 'sage').toJson());
      expect(restored.colorPalette, 'sage');
    });
  });

  group('ConfigModel backward compatibility with pre-enum saved data', () {
    test('fromJson parses legacy raw timerMode strings', () {
      final config = ConfigModel.fromJson({'timerMode': 'stopwatch'});
      expect(config.timerMode, equals(TimerMode.stopwatch));
    });

    test('fromJson parses legacy raw themeMode strings', () {
      final config = ConfigModel.fromJson({'themeMode': 'light'});
      expect(config.themeMode, equals(AppThemeMode.light));
    });

    test('fromJson parses legacy raw language strings', () {
      final config = ConfigModel.fromJson({'language': 'hi'});
      expect(config.language, equals(AppLanguage.hindi));
    });

    test('fromJson parses legacy bundled: / custom: bell strings', () {
      final config = ConfigModel.fromJson({
        'bellStart': 'bundled:singing_bell',
        'bellEnd': 'custom:/legacy/bell.mp3',
      });
      expect(config.bellStart, equals(const AudioSource.bundled('singing_bell')));
      expect(config.bellEnd, equals(const AudioSource.custom('/legacy/bell.mp3')));
    });

    test('fromJson parses a legacy unprefixed backgroundMusic path', () {
      final config =
          ConfigModel.fromJson({'backgroundMusic': '/legacy/music.mp3'});
      expect(config.backgroundMusic, equals(const AudioSource.custom('/legacy/music.mp3')));
    });

    test('fromJson falls back to defaults for unrecognized legacy values', () {
      final config = ConfigModel.fromJson({
        'timerMode': 'interval',
        'themeMode': 'sepia',
        'language': 'xx',
      });
      expect(config.timerMode, equals(TimerMode.countdown));
      expect(config.themeMode, equals(AppThemeMode.system));
      expect(config.language, equals(AppLanguage.system));
    });

    test('missing keys fall back to documented defaults', () {
      final config = ConfigModel.fromJson(<String, dynamic>{});
      expect(config.timerMode, equals(TimerMode.countdown));
      expect(config.themeMode, equals(AppThemeMode.system));
      expect(config.language, equals(AppLanguage.system));
      expect(config.bellStart, equals(ConfigModel.defaultBellStart));
    });
  });

  group('ConfigModel quoteSources ids (issue #139)', () {
    test('defaults use the source ids from assets/data/quotes.json', () {
      expect(ConfigModel.defaultQuoteSources, contains('yoga_sutras'));
      expect(ConfigModel.defaultQuoteSources, contains('upanishads'));
      expect(ConfigModel.defaultQuoteSources, isNot(contains('yoga_sutra')));
      expect(ConfigModel.defaultQuoteSources, isNot(contains('upanishad')));
    });

    test('fromJson migrates legacy yoga_sutra/upanishad ids, keeping order', () {
      final config = ConfigModel.fromJson({
        'quoteSources': ['subhashita', 'yoga_sutra', 'upanishad', 'ramayana'],
      });
      expect(config.quoteSources,
          ['subhashita', 'yoga_sutras', 'upanishads', 'ramayana']);
    });

    test('fromJson drops duplicates when legacy and current ids are both present',
        () {
      final config = ConfigModel.fromJson({
        'quoteSources': ['yoga_sutras', 'yoga_sutra', 'upanishad', 'upanishads'],
      });
      expect(config.quoteSources, ['yoga_sutras', 'upanishads']);
    });

    test('a saved config with the old default list loads as the new default list',
        () {
      final config = ConfigModel.fromJson({
        'quoteSources': [
          'subhashita',
          'yoga_sutra',
          'bhagavad_gita',
          'upanishad',
          'ramayana',
          'mahabharata',
        ],
      });
      expect(config.quoteSources, ConfigModel.defaultQuoteSources);
    });

    test('a migrated config round-trips through toJson/fromJson unchanged', () {
      final migrated =
          ConfigModel.fromJson({'quoteSources': ['yoga_sutra', 'upanishad']});
      final restored = ConfigModel.fromJson(migrated.toJson());
      expect(restored, migrated);
      expect(restored.toJson()['quoteSources'], ['yoga_sutras', 'upanishads']);
    });
  });
}
