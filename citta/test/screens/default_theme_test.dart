import 'dart:convert';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;
import 'package:provider/provider.dart';

import 'package:citta/main.dart';
import 'package:citta/models/app_language.dart';
import 'package:citta/models/config_model.dart';
import 'package:citta/providers/app_state.dart';
import 'package:citta/screens/app_root.dart';
import 'package:citta/screens/first_time_setup_screen.dart';
import 'package:citta/screens/language_selection_screen.dart';
import 'package:citta/screens/splash_screen.dart';
import 'package:citta/services/audio_service.dart';
import 'package:citta/services/quote_service.dart';
import 'package:citta/services/stats_service.dart';
import 'package:citta/services/storage_service.dart';
import 'package:citta/theme/app_palette.dart';

import '../support/fake_quotes_bundle.dart';

// Issue #200: new installs start with Hoysala, from the first screen on.
// Nobody who already uses the app sees their look change.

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

/// Builds an [AppState] that has not loaded its config yet. Must run in real
/// async, like [AppState.initialize]: the storage service captures its path
/// future in the zone it is created in.
Future<AppState> _make(WidgetTester tester, String basePath) async =>
    (await tester.runAsync(() async => _makeState(basePath)))!;

AppState _makeState(String basePath) {
  final storage = StorageService.withBasePath(basePath);
  return AppState(
    storageService: storage,
    quoteService:
        QuoteService(storage, bundle: FakeQuotesBundle.allDefaultSources()),
    audioService: AudioService.withPlayers(
      bellPlayer: _FakeAudioPlayer(),
      musicPlayer: _FakeAudioPlayer(),
      sessionFactory: () async => _FakeAudioSession(),
    ),
    statsService: const StatsService(),
  );
}

Widget _app(AppState appState) => ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: const CittaMaterialApp(),
    );

ThemeData _theme(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).first));

void _expectPalette(WidgetTester tester, AppPalette palette,
    [Brightness brightness = Brightness.light]) {
  final colors = brightness == Brightness.light
      ? palette.definition.light
      : palette.definition.dark;
  final theme = _theme(tester);
  expect(theme.brightness, brightness);
  expect(theme.colorScheme.primary, colors.primary);
  expect(theme.scaffoldBackgroundColor, colors.background);
}

/// Pumps real time too: the setup screen checks the disk when it opens.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)));
  await tester.pump();
}

void main() {
  late Directory tmpDir;

  setUp(() => tmpDir = Directory.systemTemp.createTempSync('citta_default_'));
  tearDown(() => tmpDir.deleteSync(recursive: true));

  void writeConfig(Map<String, dynamic> json) =>
      File('${tmpDir.path}/config.json').writeAsStringSync(jsonEncode(json));

  for (final brightness in Brightness.values) {
    testWidgets(
        'a fresh install shows every first-run screen in Hoysala '
        '(${brightness.name} phone)', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final appState = await _make(tester, tmpDir.path);
      await tester.runAsync(appState.initialize);
      await tester.pumpWidget(_app(appState));

      expect(find.byType(LanguageSelectionScreen), findsOneWidget);
      _expectPalette(tester, AppPalette.hoysala, brightness);

      await tester
          .runAsync(() => appState.setLanguage(AppLanguage.english));
      await tester.pump();
      await _settle(tester);
      expect(find.byType(FirstTimeSetupScreen), findsOneWidget);
      _expectPalette(tester, AppPalette.hoysala, brightness);

      await tester.runAsync(() => appState.mutateConfig(
          (c) => c.copyWith(hasCompletedFirstTimeSetup: true)));
      await tester.pump();
      expect(find.byType(SplashScreen), findsOneWidget);
      _expectPalette(tester, AppPalette.hoysala, brightness);

      final saved = jsonDecode(
          File('${tmpDir.path}/config.json').readAsStringSync()) as Map;
      expect(saved['colorPalette'], 'hoysala');
    });
  }

  group('startup', () {
    /// Starts the app the way main() does, with the config still loading,
    /// and returns the primary color while loading and on the first frame
    /// after it.
    Future<(Color, Color)> launch(WidgetTester tester) async {
      final appState = await _make(tester, tmpDir.path);
      await tester.pumpWidget(_app(appState));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final loading = _theme(tester).colorScheme.primary;

      await tester.runAsync(appState.initialize);
      await tester.pump();
      expect(find.byType(AppRoot), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      final first = _theme(tester).colorScheme.primary;

      await tester.pump(const Duration(seconds: 1));
      expect(_theme(tester).colorScheme.primary, first,
          reason: 'the palette must not fade in');
      return (loading, first);
    }

    testWidgets('a saved Sage user never sees Hoysala', (tester) async {
      writeConfig(ConfigModel(
        colorPalette: 'sage',
        hasCompletedLanguageSelection: true,
        hasCompletedFirstTimeSetup: true,
      ).toJson());
      final (loading, first) = await launch(tester);
      expect(loading, AppPalette.sage.definition.light.primary);
      expect(first, AppPalette.sage.definition.light.primary);
    });

    testWidgets('a config without a palette never shows Hoysala',
        (tester) async {
      writeConfig({'countdownDuration': 600});
      final (loading, first) = await launch(tester);
      expect(loading, AppPalette.sage.definition.light.primary);
      expect(first, AppPalette.sage.definition.light.primary);
    });

    testWidgets('a fresh install opens in full Hoysala, with no fade',
        (tester) async {
      final (_, first) = await launch(tester);
      expect(first, AppPalette.hoysala.definition.light.primary);
    });

    for (final id in ['ocean', 'hoysala', 'ilkal']) {
      testWidgets('a saved $id palette is kept', (tester) async {
        writeConfig(ConfigModel(
          colorPalette: id,
          hasCompletedLanguageSelection: true,
          hasCompletedFirstTimeSetup: true,
        ).toJson());
        final (_, first) = await launch(tester);
        expect(first,
            AppPaletteStorage.fromStorageString(id).definition.light.primary);
      });
    }
  });

  group('first-run screens fit in Hoysala', () {
    for (final size in const [Size(320, 568), Size(360, 640)]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets(
            'at ${size.width.toInt()}x${size.height.toInt()}, text x$scale',
            (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);

          final appState = await _make(tester, tmpDir.path);
          await tester.runAsync(appState.initialize);
          await tester.pumpWidget(_app(appState));

          void expectOnScreen(Finder finder) {
            final rect = tester.getRect(finder);
            expect(rect.left, greaterThanOrEqualTo(0));
            expect(rect.right, lessThanOrEqualTo(size.width));
            expect(rect.top, greaterThanOrEqualTo(0));
            expect(rect.bottom, lessThanOrEqualTo(size.height));
          }

          // Language picker, scrolled to its last entry.
          expect(find.byType(LanguageSelectionScreen), findsOneWidget);
          _expectPalette(tester, AppPalette.hoysala);
          expect(tester.takeException(), isNull);
          await tester.drag(
              find.byType(Scrollable).first, const Offset(0, -20000));
          await tester.pump();
          expect(tester.takeException(), isNull);
          expectOnScreen(find.byType(ListTile).last);

          // Welcome setup, down to its Continue button.
          await tester
              .runAsync(() => appState.setLanguage(AppLanguage.english));
          await tester.pump();
          await _settle(tester);
          expect(find.byType(FirstTimeSetupScreen), findsOneWidget);
          _expectPalette(tester, AppPalette.hoysala);
          expect(tester.takeException(), isNull);
          final button = find.byKey(const Key('firstTimeSetupContinueButton'));
          await tester.ensureVisible(button);
          await tester.pump();
          expect(tester.takeException(), isNull);
          expectOnScreen(button);

          // Opening screen.
          await tester.runAsync(() => appState.mutateConfig(
              (c) => c.copyWith(hasCompletedFirstTimeSetup: true)));
          await tester.pump();
          expect(find.byType(SplashScreen), findsOneWidget);
          await tester.pump(const Duration(seconds: 2));
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
