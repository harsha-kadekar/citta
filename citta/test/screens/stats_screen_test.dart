import 'dart:async';
import 'dart:io';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';

import 'package:citta/l10n/app_localizations.dart';
import 'package:citta/l10n/fallback_localizations_delegate.dart';
import 'package:citta/models/app_theme_mode.dart';
import 'package:citta/models/config_model.dart';
import 'package:citta/models/session_model.dart';
import 'package:citta/models/timer_mode.dart';
import 'package:citta/providers/app_state.dart';
import 'package:citta/screens/stats_screen.dart';
import 'package:citta/services/audio_service.dart';
import 'package:citta/services/quote_service.dart';
import 'package:citta/services/stats_service.dart';
import 'package:citta/services/storage_service.dart';
import 'package:citta/theme/app_palette.dart';
import 'package:citta/theme/app_theme.dart';
import 'package:citta/widgets/calendar_view.dart';

// ---------------------------------------------------------------------------
// Test doubles
// ---------------------------------------------------------------------------

class _FakeAudioPlayer implements AudioPlayerBase {
  @override Future<void> setAsset(String path) async {}
  @override Future<void> setFilePath(String path) async {}
  @override Future<void> setLoopMode(LoopMode mode) async {}
  @override Future<void> setVolume(double volume) async {}
  @override Future<void> seek(Duration position) async {}
  @override Future<void> play() async {}
  @override Future<void> pause() async {}
  @override Future<void> stop() async {}
  @override Future<void> dispose() async {}
}

class _FakeAudioSession implements AudioSessionBase {
  @override Future<void> configure(AudioSessionConfiguration _) async {}
  @override Stream<AudioInterruptionEvent> get interruptionEventStream =>
      const Stream.empty();
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Future<AppState> _makeAndInit(
  String basePath, {
  ConfigModel? initialConfig,
}) async {
  final storage = StorageService.withBasePath(basePath);
  if (initialConfig != null) {
    await storage.saveConfig(initialConfig);
  }
  final appState = AppState(
    storageService: storage,
    quoteService: QuoteService(storage),
    audioService: AudioService.withPlayers(
      bellPlayer: _FakeAudioPlayer(),
      musicPlayer: _FakeAudioPlayer(),
      sessionFactory: () async => _FakeAudioSession(),
    ),
    statsService: const StatsService(),
  );
  await appState.initialize();
  return appState;
}

SessionModel _session(String id, {DateTime? date}) => SessionModel(
      id: id,
      date: date ?? DateTime.utc(2024, 6, 1),
      duration: 600,
      timerMode: TimerMode.countdown,
      completedFully: true,
    );

Widget _testApp(AppState appState, {Locale? locale}) =>
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: MaterialApp(
        locale: locale,
        // Same delegates as main.dart, so app-only locales (he, sa, …) load.
        localizationsDelegates: const [
          AppLocalizations.delegate,
          FallbackMaterialLocalizationsDelegate(),
          GlobalWidgetsLocalizations.delegate,
          FallbackCupertinoLocalizationsDelegate(),
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const StatsScreen(),
      ),
    );

Widget _lightTestApp(AppState appState) => ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const StatsScreen(),
      ),
    );

Widget _darkTestApp(AppState appState) => ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: MaterialApp(
        theme: AppTheme.darkTheme(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const StatsScreen(),
      ),
    );

// Resolves the palette and theme mode from the config on every change, the
// same way main.dart does.
Widget _configThemedTestApp(AppState appState) =>
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: Consumer<AppState>(
        builder: (context, appState, _) {
          final palette =
              AppPaletteStorage.fromStorageString(appState.config.colorPalette);
          return MaterialApp(
            theme: AppTheme.lightTheme(palette),
            darkTheme: AppTheme.darkTheme(palette),
            themeMode: AppTheme.themeMode(appState.config.themeMode),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const StatsScreen(),
          );
        },
      ),
    );

// ---------------------------------------------------------------------------
// Tests
//
// NOTE: AppState methods that do file IO (addSession, updateConfig, …) must be
// called via tester.runAsync() inside testWidgets; real IO does not resolve
// inside fakeAsync, which is what testWidgets uses.
// ---------------------------------------------------------------------------

void main() {
  group('StatsScreen — stats display', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_stats_test_');
      appState = await _makeAndInit(tmpDir.path);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('1. shows zero total sessions initially', (tester) async {
      await tester.pumpWidget(_testApp(appState));
      await tester.pump();

      expect(find.text('0'), findsWidgets);
    });

    testWidgets('2. total sessions updates after addSession', (tester) async {
      await tester.pumpWidget(_testApp(appState));
      await tester.pump();

      await tester.runAsync(() => appState.addSession(_session('s1')));
      await tester.pump();

      expect(find.text('1'), findsWidgets,
          reason: 'totalSessions stat card must update after a session is added');
    });

    testWidgets('3. calendar is hidden when calendarViewEnabled is false', (tester) async {
      await tester.pumpWidget(_testApp(appState));
      await tester.pump();

      expect(find.byType(CalendarView), findsNothing);
    });

    testWidgets('4. calendar appears after calendarViewEnabled is set to true',
        (tester) async {
      await tester.pumpWidget(_testApp(appState));
      await tester.pump();

      await tester.runAsync(() => appState.updateConfig(
            appState.config.copyWith(calendarViewEnabled: true),
          ));
      await tester.pump();

      expect(find.byType(CalendarView), findsOneWidget);
    });

    testWidgets(
        '5. unrelated config change (timerMode) does not remove stats from screen',
        (tester) async {
      await tester.runAsync(() => appState.addSession(_session('s1')));
      await tester.pumpWidget(_testApp(appState));
      await tester.pump();

      expect(find.text('1'), findsWidgets);

      await tester.runAsync(() => appState.updateConfig(
            appState.config.copyWith(timerMode: TimerMode.stopwatch),
          ));
      await tester.pump();

      expect(find.text('1'), findsWidgets,
          reason: 'a timerMode config change must not clear or corrupt the stats display');
    });
  });

  group('StatsScreen — calendar toggle', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_stats_cal_test_');
      appState = await _makeAndInit(
        tmpDir.path,
        initialConfig: ConfigModel(calendarViewEnabled: true),
      );
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('6. calendar disappears after calendarViewEnabled is set to false',
        (tester) async {
      await tester.pumpWidget(_testApp(appState));
      await tester.pump();

      expect(find.byType(CalendarView), findsOneWidget);

      await tester.runAsync(() => appState.updateConfig(
            appState.config.copyWith(calendarViewEnabled: false),
          ));
      await tester.pump();

      expect(find.byType(CalendarView), findsNothing,
          reason: 'disabling calendarViewEnabled must hide the CalendarView');
    });
  });

  group('StatsScreen — dark mode', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_stats_dark_test_');
      appState = await _makeAndInit(tmpDir.path);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
        '7. stat cards never use the literal light-theme surface color under dark theme',
        (tester) async {
      await tester.pumpWidget(_darkTestApp(appState));
      await tester.pump();

      final lightSurfaceCards = find.byWidgetPredicate((widget) =>
          widget is Container &&
          (widget.decoration as BoxDecoration?)?.color == AppColors.surface);

      expect(lightSurfaceCards, findsNothing,
          reason:
              'stat cards must adapt to the dark theme instead of hardcoding light AppColors');
    });
  });

  group('StatsScreen — streak icon color', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_stats_streak_test_');
      appState = await _makeAndInit(tmpDir.path);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('8. current streak icon uses the theme tertiary color in light mode',
        (tester) async {
      await tester.pumpWidget(_lightTestApp(appState));
      await tester.pump();

      final icon =
          tester.widget<Icon>(find.byIcon(Icons.local_fire_department));

      expect(icon.color, AppColors.tertiary,
          reason:
              'the current-streak icon must come from colorScheme.tertiary, not a stray hardcoded literal');
    });

    testWidgets('9. current streak icon uses the dark theme tertiary color under dark theme',
        (tester) async {
      await tester.pumpWidget(_darkTestApp(appState));
      await tester.pump();

      final icon =
          tester.widget<Icon>(find.byIcon(Icons.local_fire_department));

      expect(icon.color, DarkAppColors.tertiary,
          reason:
              'the current-streak icon must adapt to dark mode via colorScheme.tertiary');
      expect(icon.color, isNot(AppColors.tertiary),
          reason:
              'the current-streak icon must not stay pinned to the light-theme literal under dark theme');
    });
  });

  // Issue #196: text, hints and the average icon kept Sage's colors whichever
  // palette was selected.
  group('StatsScreen — switching palette while open', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_stats_palette_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(
              themeMode: AppThemeMode.light,
              colorPalette: AppPalette.sage.toStorageString()));
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    Color? textColor(WidgetTester tester, String text) =>
        tester.widget<Text>(find.text(text)).style?.color;

    Color? averageIconColor(WidgetTester tester) =>
        tester.widget<Icon>(find.byIcon(Icons.schedule)).color;

    testWidgets('recolors the open screen, in light and then dark mode',
        (tester) async {
      await tester.pumpWidget(_configThemedTestApp(appState));
      await tester.pumpAndSettle();

      final l10n =
          AppLocalizations.of(tester.element(find.byType(StatsScreen)))!;
      final unit = l10n.statsDays(0);
      expect(textColor(tester, l10n.statsAverage), AppColors.textHint);
      expect(averageIconColor(tester), AppColors.accent);

      await tester.runAsync(() => appState.mutateConfig(
          (c) => c.copyWith(colorPalette: AppPalette.ocean.toStorageString())));
      await tester.pumpAndSettle();

      final light = AppPalette.ocean.definition.light;
      expect(textColor(tester, l10n.statsAverage), light.textHint);
      expect(tester.widget<Text>(find.text(unit).first).style?.color,
          light.textSecondary);
      expect(averageIconColor(tester), isNot(AppColors.accent));

      await tester.runAsync(() => appState
          .mutateConfig((c) => c.copyWith(themeMode: AppThemeMode.dark)));
      await tester.pumpAndSettle();

      final dark = AppPalette.ocean.definition.dark;
      expect(textColor(tester, l10n.statsAverage), dark.textHint);
      expect(tester.widget<Text>(find.text(unit).first).style?.color,
          dark.textSecondary);
      expect(averageIconColor(tester), isNot(DarkAppColors.accent));
    });
  });

  // Issue #158: the stat card draws the number and the statsDays unit side by
  // side, so the unit must be the form that reads right after a digit.
  group('StatsScreen — day unit next to the number', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_stats_unit_test_');
      appState = await _makeAndInit(tmpDir.path);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('10. Hebrew 2-day streak shows "2 ימים", not the dual',
        (tester) async {
      await tester.pumpWidget(
          _testApp(appState, locale: const Locale('he')));
      await tester.pump();

      // Two consecutive past days: longest streak 2, current streak 0.
      await tester.runAsync(() async {
        await appState.addSession(
            _session('s1', date: DateTime(2024, 6, 1, 12)));
        await appState.addSession(
            _session('s2', date: DateTime(2024, 6, 2, 12)));
      });
      await tester.pump();

      expect(appState.stats.longestStreak, 2);
      // Total sessions also shows "2", so look inside the longest-streak card.
      final longestCard = find
          .ancestor(
            of: find.byIcon(Icons.emoji_events),
            matching: find.byType(Column),
          )
          .first;
      expect(find.descendant(of: longestCard, matching: find.text('2')),
          findsOneWidget);
      expect(find.descendant(of: longestCard, matching: find.text('ימים')),
          findsOneWidget);
      expect(find.text('ימים'), findsNWidgets(2),
          reason: 'both streak cards show the plural next to the number');
      expect(find.text('יומיים'), findsNothing,
          reason: 'the dual already means "two days"; "2 יומיים" doubles up');
    });

    testWidgets('11. Portuguese zero streak shows "0 dias", not "0 dia"',
        (tester) async {
      await tester.pumpWidget(
          _testApp(appState, locale: const Locale('pt')));
      await tester.pump();

      expect(find.text('dias'), findsNWidgets(2),
          reason: 'both zero-day streak cards use the plural');
      expect(find.text('dia'), findsNothing);
    });
  });
}
