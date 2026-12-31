import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;
import 'package:provider/provider.dart';

import 'package:citta/l10n/app_localizations.dart';
import 'package:citta/models/audio_source.dart';
import 'package:citta/models/config_model.dart';
import 'package:citta/models/quote_model.dart';
import 'package:citta/models/timer_mode.dart';
import 'package:citta/providers/app_state.dart';
import 'package:citta/models/session_model.dart';
import 'package:citta/screens/home_screen.dart';
import 'package:citta/screens/notes_screen.dart';
import 'package:citta/screens/session_complete_screen.dart';
import 'package:citta/services/audio_service.dart';
import 'package:citta/services/quote_service.dart';
import 'package:citta/services/stats_service.dart';
import 'package:citta/services/storage_service.dart';
import 'package:citta/theme/app_theme.dart';
import 'package:citta/widgets/quote_card.dart';

import '../support/fake_audio_player.dart';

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

/// Throws on its first [clearInProgressSession] call, then behaves normally —
/// simulates a transient I/O failure to verify a failing marker op doesn't
/// permanently disable later checkpoints (see home_screen.dart's
/// _enqueueMarkerOp, which must reset its chain regardless of success/failure).
class _ThrowOnceClearStorageService extends StorageService {
  _ThrowOnceClearStorageService(super.basePath) : super.withBasePath();
  bool _hasThrown = false;

  @override
  Future<void> clearInProgressSession() async {
    if (!_hasThrown) {
      _hasThrown = true;
      throw Exception('simulated transient clear failure');
    }
    return super.clearInProgressSession();
  }
}

/// Fails every [saveSessions] call, simulating a session write that never
/// lands (disk full, I/O error), and records that one was attempted.
class _FailingSaveStorageService extends StorageService {
  _FailingSaveStorageService(super.basePath) : super.withBasePath();
  int saveAttempts = 0;

  @override
  Future<void> saveSessions(List<SessionModel> sessions) async {
    saveAttempts++;
    throw Exception('simulated session write failure');
  }
}

/// Fails the first [failures] [saveSessions] calls, then behaves normally —
/// a session write that fails once (or twice) and then works on a retry.
class _FailFirstSavesStorageService extends StorageService {
  _FailFirstSavesStorageService(super.basePath, {required this.failures})
      : super.withBasePath();
  int failures;
  int attempts = 0;

  @override
  Future<void> saveSessions(List<SessionModel> sessions) async {
    attempts++;
    if (failures > 0) {
      failures--;
      throw Exception('simulated session write failure');
    }
    return super.saveSessions(sessions);
  }
}

/// Holds the next [clearInProgressSession] call until [gate] completes — a
/// slow marker clear.
class _GatedClearStorageService extends StorageService {
  _GatedClearStorageService(super.basePath) : super.withBasePath();
  Completer<void>? gate;

  @override
  Future<void> clearInProgressSession() async {
    final pending = gate;
    if (pending != null) {
      gate = null;
      await pending.future;
    }
    return super.clearInProgressSession();
  }
}

/// Holds the next [saveSessions] call until [gate] completes, then fails it
/// if [failHeld] is set — a slow store that ends in a failure.
class _GatedFailingSaveStorageService extends StorageService {
  _GatedFailingSaveStorageService(super.basePath) : super.withBasePath();
  Completer<void>? gate;
  bool failHeld = false;
  int finishedSaves = 0;

  @override
  Future<void> saveSessions(List<SessionModel> sessions) async {
    final pending = gate;
    if (pending != null) {
      gate = null;
      await pending.future;
      finishedSaves++;
      if (failHeld) throw Exception('simulated slow failing session write');
    }
    return super.saveSessions(sessions);
  }
}

/// Holds every [saveSessions] call until [gate] completes, while a gate is
/// set — stands in for a slow session write.
class _GatedSaveStorageService extends StorageService {
  _GatedSaveStorageService(super.basePath) : super.withBasePath();
  Completer<void>? gate;
  int completedSaves = 0;

  @override
  Future<void> saveSessions(List<SessionModel> sessions) async {
    final pending = gate;
    if (pending != null) await pending.future;
    await super.saveSessions(sessions);
    completedSaves++;
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Builds and fully initialises an [AppState] from [basePath].
/// Optionally pre-writes [initialConfig] before calling initialize() so that
/// the loaded config reflects the desired settings.
/// All file I/O happens here — call this from setUp(), NOT from testWidgets().
Future<AppState> _makeAndInit(
  String basePath, {
  ConfigModel? initialConfig,
  AudioPlayerBase? musicPlayer,
  AudioPlayerBase? bellPlayer,
}) async {
  final storage = StorageService.withBasePath(basePath);
  if (initialConfig != null) {
    await storage.saveConfig(initialConfig);
  }
  final appState = AppState(
    storageService: storage,
    quoteService: QuoteService(storage),
    audioService: AudioService.withPlayers(
      bellPlayer: bellPlayer ?? _FakeAudioPlayer(),
      musicPlayer: musicPlayer ?? _FakeAudioPlayer(),
      sessionFactory: () async => _FakeAudioSession(),
    ),
    statsService: const StatsService(),
  );
  await appState.initialize();
  return appState;
}

/// Like [_makeAndInit] but wires in a caller-supplied [StorageService], for
/// tests that need a fake with injected failure behavior.
Future<AppState> _makeAndInitWithStorage(StorageService storage) async {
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

Widget _testApp(AppState appState, {ThemeData? theme}) =>
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: MaterialApp(
        theme: theme,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    );

/// Reads the in-progress marker file directly, without going through
/// [StorageService.loadInProgressSession] (which calls `recoverIfNeeded` —
/// that method assumes a dangling `.tmp` file with no main file means a
/// previous run crashed, and "recovers" by renaming `.tmp` to the main path.
/// Calling it while [StorageService.saveInProgressSession]'s atomic write is
/// still in flight steals its `.tmp` file out from under it, corrupting the
/// write). This helper only ever reads the settled main file, so it's safe
/// to call repeatedly while a write may still be in progress.
Future<Map<String, dynamic>?> _readMarkerFile(String path) async {
  final file = File(path);
  if (!await file.exists()) return null;
  try {
    final content = await file.readAsString();
    return jsonDecode(content) as Map<String, dynamic>;
  } catch (_) {
    // Transient: caught mid-rename or mid-write. Caller retries.
    return null;
  }
}

/// Polls the in-progress marker file at [markerPath] until [predicate] is
/// satisfied or [timeout] elapses. The marker is written by a fire-and-forget
/// disk I/O call, so a fixed delay before reading it back is prone to
/// flaking under slow/loaded runners; polling waits only as long as needed.
Future<Map<String, dynamic>?> _waitForMarker(
  WidgetTester tester,
  String markerPath,
  bool Function(Map<String, dynamic>? data) predicate, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (true) {
    final data = await tester.runAsync(() => _readMarkerFile(markerPath));
    if (predicate(data) || DateTime.now().isAfter(deadline)) return data;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

/// Polls the widget tree via [predicate] until it's satisfied or [timeout]
/// elapses — same real-I/O-draining technique as [_waitForMarker], for
/// waits gated on a real disk write (e.g. NotesScreen's save-then-pop)
/// rather than the in-progress marker file specifically.
Future<void> _waitForCondition(
  WidgetTester tester,
  bool Function() predicate, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (true) {
    if (predicate() || DateTime.now().isAfter(deadline)) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

/// Asserts the in-progress marker at [markerPath] exists, via [_waitForMarker].
/// Call before stopping/completing a session so a later "marker cleared"
/// check can't pass trivially on a marker that was never written.
Future<void> _expectMarkerWritten(
  WidgetTester tester,
  String markerPath,
) async {
  final data = await _waitForMarker(tester, markerPath, (data) => data != null);
  expect(data, isNotNull, reason: 'marker must exist before stop');
}

/// Asserts the in-progress marker at [markerPath] has been cleared, via
/// [_waitForMarker]. This drains the real, unmocked clearInProgressSession
/// disk write before the test returns, so it can't leak into a later test's
/// FakeAsync zone and surface as a misattributed failure there.
Future<void> _expectMarkerCleared(
  WidgetTester tester,
  String markerPath,
) async {
  final data = await _waitForMarker(tester, markerPath, (data) => data == null);
  expect(data, isNull,
      reason: 'in-progress marker must be cleared once the session stops');
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  // Each group manages its own tmpDir + AppState so configs don't bleed
  // across tests, and all file I/O stays in setUp (outside fakeAsync).

  group('HomeScreen – manually stop countdown', () {
    late Directory tmpDir;
    late AppState appState;
    late String markerPath;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      // Default config is countdown — no initialConfig override needed.
      appState = await _makeAndInit(tmpDir.path);
      markerPath = '${tmpDir.path}/in_progress_session.json';
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
      '1. manually stopping a countdown session persists completedFully=false',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();

        await tester.tap(find.text('Begin'));
        await tester.pump();

        await _expectMarkerWritten(tester, markerPath);

        await tester.tap(find.byIcon(Icons.stop_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350)); // push animation

        expect(find.byType(SessionCompleteScreen), findsOneWidget);
        final screen = tester.widget<SessionCompleteScreen>(
          find.byType(SessionCompleteScreen),
        );
        expect(screen.session.completedFully, isFalse);

        await _expectMarkerCleared(tester, markerPath);

        // Drain SessionCompleteScreen's 3-second auto-advance timer.
        await tester.pump(const Duration(seconds: 4));
      },
    );
  });

  group('HomeScreen – stop stopwatch', () {
    late Directory tmpDir;
    late AppState appState;
    late String markerPath;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      // Pre-write stopwatch config before initialize() so AppState loads it.
      appState = await _makeAndInit(
        tmpDir.path,
        initialConfig: ConfigModel(timerMode: TimerMode.stopwatch),
      );
      markerPath = '${tmpDir.path}/in_progress_session.json';
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
      '2. stopping a stopwatch session persists completedFully=true',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();

        await tester.tap(find.text('Begin'));
        await tester.pump();

        await _expectMarkerWritten(tester, markerPath);

        await tester.tap(find.byIcon(Icons.stop_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.byType(SessionCompleteScreen), findsOneWidget);
        final screen = tester.widget<SessionCompleteScreen>(
          find.byType(SessionCompleteScreen),
        );
        expect(screen.session.completedFully, isTrue);

        await _expectMarkerCleared(tester, markerPath);

        // Drain SessionCompleteScreen's 3-second auto-advance timer.
        await tester.pump(const Duration(seconds: 4));
      },
    );
  });

  group('HomeScreen – unrelated config change leaves screen intact', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      appState = await _makeAndInit(tmpDir.path);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
      '3a. toggling calendarViewEnabled does not affect the Begin button or config summary',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();

        expect(find.text('Begin'), findsOneWidget);

        await tester.runAsync(() => appState.updateConfig(
              appState.config.copyWith(calendarViewEnabled: true),
            ));
        await tester.pump();

        expect(find.text('Begin'), findsOneWidget,
            reason: 'toggling calendarViewEnabled must not crash or clear HomeScreen');
      },
    );
  });

  group('HomeScreen – natural countdown completion', () {
    late Directory tmpDir;
    late AppState appState;
    late String markerPath;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      // Pre-write a 1-second countdown so the timer fires quickly in tests.
      appState = await _makeAndInit(
        tmpDir.path,
        initialConfig: ConfigModel(countdownDuration: 1),
      );
      markerPath = '${tmpDir.path}/in_progress_session.json';
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
      '3. countdown that reaches its target persists completedFully=true',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();

        await tester.tap(find.text('Begin'));
        await tester.pump();

        await _expectMarkerWritten(tester, markerPath);

        // Advance fake time past the 1-second target so onComplete fires.
        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(milliseconds: 350)); // push animation

        expect(find.byType(SessionCompleteScreen), findsOneWidget);
        final screen = tester.widget<SessionCompleteScreen>(
          find.byType(SessionCompleteScreen),
        );
        expect(screen.session.completedFully, isTrue);

        await _expectMarkerCleared(tester, markerPath);

        // Drain SessionCompleteScreen's 3-second auto-advance timer.
        await tester.pump(const Duration(seconds: 4));
      },
    );
  });

  group('HomeScreen – in-progress session marker', () {
    late Directory tmpDir;
    late AppState appState;
    late String markerPath;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      appState = await _makeAndInit(tmpDir.path);
      markerPath = '${tmpDir.path}/in_progress_session.json';
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
      '4. starting a session writes the in-progress marker',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();

        await tester.tap(find.text('Begin'));
        await tester.pump();

        final data = await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null,
        );

        expect(data, isNotNull,
            reason: 'in-progress marker must be written when a session starts');
        expect(data!['elapsedSeconds'], 0);
      },
    );

    testWidgets(
      '5. backgrounding a running session updates the marker with elapsed seconds',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();

        await tester.tap(find.text('Begin'));
        // Advance 5 seconds so elapsedSeconds > 0.
        await tester.pump(const Duration(seconds: 5));

        // Simulate app going to background.
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pump();

        final data = await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null && (data['elapsedSeconds'] as int) >= 5,
        );

        expect(data, isNotNull);
        expect((data!['elapsedSeconds'] as int) >= 5, isTrue,
            reason: 'marker must record elapsed seconds on background');
      },
    );

    testWidgets(
      '7. backgrounding a paused session updates the marker with current elapsed seconds',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();

        await tester.tap(find.text('Begin'));
        // Advance 5 seconds so elapsedSeconds > 0.
        await tester.pump(const Duration(seconds: 5));

        // Manually pause the session.
        await tester.tap(find.byIcon(Icons.pause_rounded));
        await tester.pump();

        // Simulate app going to background while the timer is already paused.
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pump();

        final data = await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null && (data['elapsedSeconds'] as int) >= 5,
        );

        expect(data, isNotNull,
            reason: 'marker must be written even when the session was already paused before backgrounding');
        expect((data!['elapsedSeconds'] as int) >= 5, isTrue,
            reason: 'marker must record elapsed seconds from the paused session');
      },
    );

    testWidgets(
      '6. stopping a session normally clears the in-progress marker',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();

        await tester.tap(find.text('Begin'));
        await tester.pump();

        await _expectMarkerWritten(tester, markerPath);

        await tester.tap(find.byIcon(Icons.stop_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        await _expectMarkerCleared(tester, markerPath);

        // Drain SessionCompleteScreen's 3-second auto-advance timer.
        await tester.pump(const Duration(seconds: 4));
      },
    );
  });

  group('HomeScreen – continuous checkpointing (issue #39)', () {
    late Directory tmpDir;
    late AppState appState;
    late String markerPath;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      appState = await _makeAndInit(tmpDir.path);
      markerPath = '${tmpDir.path}/in_progress_session.json';
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
      '8. a session running past 30s without backgrounding checkpoints the '
      'marker, so a crash before backgrounding does not lose all progress',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();

        await tester.tap(find.text('Begin'));
        await tester.pump();

        // Never backgrounded — the only thing that can update the marker
        // past the initial elapsedSeconds=0 write is periodic checkpointing.
        await tester.pump(const Duration(seconds: 31));

        final data = await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null && (data['elapsedSeconds'] as int) >= 30,
        );

        expect(data, isNotNull,
            reason: 'marker must be periodically checkpointed while running');
        expect((data!['elapsedSeconds'] as int) >= 30, isTrue,
            reason: 'checkpoint must reflect elapsed time, not the initial 0');
      },
    );

    testWidgets(
      '9. pausing a running session immediately checkpoints the marker',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();

        await tester.tap(find.text('Begin'));
        // Advance only 5s — well short of the periodic checkpoint cadence,
        // so any updated marker must come from the pause transition itself.
        await tester.pump(const Duration(seconds: 5));

        await tester.tap(find.byIcon(Icons.pause_rounded));
        await tester.pump();

        final data = await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null && (data['elapsedSeconds'] as int) >= 5,
        );

        expect(data, isNotNull);
        expect((data!['elapsedSeconds'] as int) >= 5, isTrue,
            reason: 'pausing must checkpoint the marker immediately');
      },
    );

    testWidgets(
      '10. resuming a paused session checkpoints the marker again',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();

        await tester.tap(find.text('Begin'));
        await tester.pump(const Duration(seconds: 5));

        await tester.tap(find.byIcon(Icons.pause_rounded));
        await tester.pump();
        await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null && (data['elapsedSeconds'] as int) >= 5,
        );

        // Delete the marker to simulate it being lost, so the only way it
        // can reappear is if resume() writes its own fresh checkpoint —
        // the periodic 30s cadence can't have fired yet at this point.
        await tester.runAsync(() => File(markerPath).delete());

        await tester.tap(find.byIcon(Icons.play_arrow_rounded));
        await tester.pump();

        final data = await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null,
        );

        expect(data, isNotNull,
            reason: 'resuming must checkpoint the marker immediately, not '
                'just rely on the periodic cadence');
        expect((data!['elapsedSeconds'] as int) >= 5, isTrue);
      },
    );
  });

  group('HomeScreen – marker queue resilience (issue #39 code review)', () {
    late Directory tmpDir;
    late String markerPath;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      markerPath = '${tmpDir.path}/in_progress_session.json';
      appState = await _makeAndInitWithStorage(
        _ThrowOnceClearStorageService(tmpDir.path),
      );
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
      '11. a clear that throws does not permanently disable later '
      'checkpoints',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();

        // Session 1: start then immediately stop. The stop path's clear
        // throws once (by design of the fake), simulating a transient I/O
        // error — swallowed by the existing try/catch in _onSessionComplete.
        await tester.tap(find.text('Begin'));
        await tester.pump();
        final firstMarker = await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null,
        );
        expect(firstMarker, isNotNull);
        final firstSessionId = firstMarker!['id'];

        await tester.tap(find.byIcon(Icons.stop_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        // Force-elapse SessionCompleteScreen's 3-second auto-advance timer —
        // it's a bare Future.delayed, not an active animation, so
        // pumpAndSettle (which only waits out scheduled frames) wouldn't
        // elapse it on its own.
        await tester.pump(const Duration(seconds: 4));
        // Now let NotesScreen's own incoming transition animation (an
        // active AnimationController) finish; pumpAndSettle is the right
        // tool for that part.
        await tester.pumpAndSettle();

        // Skip past NotesScreen (its save-then-pop is real I/O, so poll
        // rather than assume a fixed number of pumps suffices) to get back
        // to HomeScreen's idle "Begin" state.
        await tester.tap(find.text('Skip'));
        await tester.pump();
        await _waitForCondition(
          tester,
          () => find.text('Begin').evaluate().isNotEmpty,
        );
        // Let the pop transition's exit animation fully settle so a tap on
        // "Begin" doesn't hit-test against a still-departing overlay layer.
        await tester.pumpAndSettle();

        // Session 2: if the marker-op queue was poisoned by session 1's
        // failing clear, this save silently never runs its write, and the
        // marker stays stuck with session 1's id forever.
        await tester.tap(find.text('Begin'));
        await tester.pump();

        final secondMarker = await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null && data['id'] != firstSessionId,
        );

        expect(secondMarker, isNotNull);
        expect(secondMarker!['id'], isNot(firstSessionId),
            reason: 'a failing clear must not permanently disable future '
                'marker checkpoints');
      },
    );
  });

  group('HomeScreen — dark mode (issue #60)', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_dark_test_');
      appState = await _makeAndInit(tmpDir.path);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
      '12. idle-state start button never hardcodes light-theme AppColors.primary '
      'under the dark theme',
      (tester) async {
        await tester.pumpWidget(_testApp(appState, theme: AppTheme.darkTheme()));
        await tester.pump();

        final lightPrimaryCircles = find.byWidgetPredicate((widget) =>
            widget is Container &&
            (widget.decoration as BoxDecoration?)?.shape == BoxShape.circle &&
            (widget.decoration as BoxDecoration?)?.color == AppColors.primary);

        expect(lightPrimaryCircles, findsNothing,
            reason: 'start button must adapt to the dark theme instead of '
                'hardcoding light-theme AppColors.primary');
      },
    );

    testWidgets(
      '13. config-summary tune icon/label adapt to DarkAppColors.textSecondary '
      'under the dark theme',
      (tester) async {
        await tester.pumpWidget(_testApp(appState, theme: AppTheme.darkTheme()));
        await tester.pump();

        final tuneIcon = tester.widget<Icon>(find.byIcon(Icons.tune));
        expect(tuneIcon.color, isNot(AppColors.textSecondary),
            reason: 'tune icon must not hardcode light-theme '
                'AppColors.textSecondary');
        expect(tuneIcon.color, DarkAppColors.textSecondary);
      },
    );

    testWidgets(
      '14. start button label uses colorScheme.onPrimary so it stays readable '
      'against the dark-theme primary background (codex review, issue #60)',
      (tester) async {
        await tester.pumpWidget(_testApp(appState, theme: AppTheme.darkTheme()));
        await tester.pump();

        final beginText = tester.widget<Text>(find.text('Begin'));
        expect(beginText.style?.color, isNot(Colors.white),
            reason: 'label must not hardcode white — under the dark theme '
                'the button background is the lighter DarkAppColors.primary, '
                'so white text loses contrast');
        expect(beginText.style?.color, Colors.black,
            reason: "must follow the dark theme's colorScheme.onPrimary");
      },
    );
  });

  group('HomeScreen – missing custom bell file (issue #220)', () {
    late Directory tmpDir;
    late AppState appState;
    late String markerPath;
    late FakeAudioPlayer bell;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      bell = FakeAudioPlayer();
      appState = await _makeAndInit(
        tmpDir.path,
        initialConfig: ConfigModel(
          countdownDuration: 5,
          bellStart: AudioSource.custom('${tmpDir.path}/custom_audio/gone.mp3'),
        ),
        bellPlayer: bell,
      );
      markerPath = '${tmpDir.path}/in_progress_session.json';
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('the session start plays the default start bell instead',
        (tester) async {
      await tester.pumpWidget(_testApp(appState));
      await tester.pump();
      bell.calls.clear();

      await tester.tap(find.text('Begin'));
      await tester.pump();
      await _expectMarkerWritten(tester, markerPath);

      expect(bell.calls, contains('setAsset:assets/sounds/bright-tibetan-bell.mp3'));
      expect(bell.calls.where((c) => c.startsWith('setFilePath:')), isEmpty);
      expect(appState.config.bellStart.path,
          '${tmpDir.path}/custom_audio/gone.mp3',
          reason: 'the saved config is not changed');

      await tester.tap(find.byIcon(Icons.stop_rounded));
      await tester.pump();
      await _expectMarkerCleared(tester, markerPath);
      await tester.pump(const Duration(seconds: 4));
    });
  });

  group('HomeScreen – background music follows the session (issue #185)', () {
    late Directory tmpDir;
    late AppState appState;
    late String markerPath;
    late FakeAudioPlayer music;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      music = FakeAudioPlayer(playStaysPending: true);
      appState = await _makeAndInit(
        tmpDir.path,
        initialConfig: ConfigModel(
          countdownDuration: 5,
          backgroundMusic: const AudioSource.custom('/music.mp3'),
        ),
        musicPlayer: music,
      );
      markerPath = '${tmpDir.path}/in_progress_session.json';
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    Future<void> begin(WidgetTester tester) async {
      await tester.pumpWidget(_testApp(appState));
      await tester.pump();
      await tester.tap(find.text('Begin'));
      await tester.pump();
      await _expectMarkerWritten(tester, markerPath);
      expect(music.isPlaying, isTrue);
    }

    testWidgets('15. music stops when the countdown finishes', (tester) async {
      await begin(tester);

      await tester.pump(const Duration(seconds: 5));
      await tester.pump();

      expect(music.isPlaying, isFalse);

      await _expectMarkerCleared(tester, markerPath);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('16. music stops when the session is stopped early',
        (tester) async {
      await begin(tester);

      await tester.tap(find.byIcon(Icons.stop_rounded));
      await tester.pump();

      expect(music.isPlaying, isFalse);

      await _expectMarkerCleared(tester, markerPath);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('17. music pauses and resumes with the timer', (tester) async {
      await begin(tester);

      await tester.tap(find.byIcon(Icons.pause_rounded));
      await tester.pump();
      expect(music.isPlaying, isFalse);

      await tester.tap(find.byIcon(Icons.play_arrow_rounded));
      await tester.pump();
      expect(music.isPlaying, isTrue);
    });

    testWidgets(
        '18. backgrounding pauses the music until the user resumes the session',
        (tester) async {
      addTearDown(() => tester.binding
          .handleAppLifecycleStateChanged(AppLifecycleState.resumed));
      await begin(tester);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(music.isPlaying, isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(music.isPlaying, isFalse);

      await tester.tap(find.byIcon(Icons.play_arrow_rounded));
      await tester.pump();
      expect(music.isPlaying, isTrue);
    });

    testWidgets('19. music stops when the screen goes away mid-session',
        (tester) async {
      await begin(tester);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(music.isPlaying, isFalse);
    });
  });

  // Issue #218: a finished session used to be written only by Save or Skip
  // on Session Notes, so Back there, or Android killing the app while it was
  // open, lost the session. It is now stored as soon as the sit ends.
  group('HomeScreen – a finished session is stored before Session Notes '
      '(issue #218)', () {
    late Directory tmpDir;
    late AppState appState;
    late String markerPath;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      appState = await _makeAndInit(tmpDir.path);
      markerPath = '${tmpDir.path}/in_progress_session.json';
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    /// Begins a session, waits for its marker, then stops it. Returns the
    /// finished session SessionCompleteScreen was given.
    Future<SessionModel> beginAndStop(WidgetTester tester) async {
      await tester.pumpWidget(_testApp(appState));
      await tester.pump();
      await tester.tap(find.text('Begin'));
      await tester.pump(const Duration(seconds: 2));
      await _expectMarkerWritten(tester, markerPath);

      await tester.tap(find.byIcon(Icons.stop_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350)); // push animation
      return tester
          .widget<SessionCompleteScreen>(find.byType(SessionCompleteScreen))
          .session;
    }

    /// Moves past SessionCompleteScreen's auto-advance onto Session Notes.
    Future<void> advanceToNotes(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.byType(NotesScreen), findsOneWidget);
    }

    testWidgets(
      '20. stopping a session stores it before Save or Skip is pressed',
      (tester) async {
        final session = await beginAndStop(tester);

        await _waitForCondition(
          tester,
          () => appState.sessions.any((s) => s.id == session.id),
        );

        expect(find.byType(SessionCompleteScreen), findsOneWidget,
            reason: 'checked while the user has not reached Save or Skip');
        expect(appState.sessions.where((s) => s.id == session.id),
            hasLength(1));
        final onDisk = await tester.runAsync(
          () => StorageService.withBasePath(tmpDir.path).loadSessions(),
        );
        expect(onDisk!.where((s) => s.id == session.id), hasLength(1),
            reason: 'the finished session must be written to disk, not only '
                'held in memory');

        await _expectMarkerCleared(tester, markerPath);
        await tester.pump(const Duration(seconds: 4));
      },
    );

    testWidgets(
      '21. the app being killed while Session Notes is open keeps the '
      'session, stored once',
      (tester) async {
        final session = await beginAndStop(tester);
        await advanceToNotes(tester);
        await _expectMarkerCleared(tester, markerPath);
        await _waitForCondition(
          tester,
          () => appState.sessions.any((s) => s.id == session.id),
        );

        // A fresh launch on the same files stands in for the process dying
        // here: anything only held by the notes screen is gone.
        final relaunched =
            await tester.runAsync(() => _makeAndInit(tmpDir.path));

        expect(relaunched!.sessions.where((s) => s.id == session.id),
            hasLength(1),
            reason: 'the session must survive a kill on Session Notes, and '
                'start-up recovery must not add a second copy');
      },
    );

    testWidgets(
      '22. Back on Session Notes returns home and keeps the session once, '
      'without notes',
      (tester) async {
        final session = await beginAndStop(tester);
        await advanceToNotes(tester);

        await tester.binding.handlePopRoute();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.byType(NotesScreen), findsNothing);
        expect(find.text('Begin'), findsOneWidget);
        await _waitForCondition(
          tester,
          () => appState.sessions.any((s) => s.id == session.id),
        );
        final kept = appState.sessions.where((s) => s.id == session.id);
        expect(kept, hasLength(1));
        expect(kept.single.notes, isNull);

        await _expectMarkerCleared(tester, markerPath);
      },
    );
  });

  group('HomeScreen – a session write that fails keeps the marker '
      '(issue #218)', () {
    late Directory tmpDir;
    late _FailingSaveStorageService storage;
    late AppState appState;
    late String markerPath;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      markerPath = '${tmpDir.path}/in_progress_session.json';
      storage = _FailingSaveStorageService(tmpDir.path);
      appState = await _makeAndInitWithStorage(storage);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
      '29. if storing the finished session fails, its marker records the final '
      'duration and how it ended, so recovery rebuilds it as it finished',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();
        await tester.tap(find.text('Begin'));
        await tester.pump();
        // Only the start marker (elapsed 0) is written: no checkpoint yet.
        final start =
            await _waitForMarker(tester, markerPath, (data) => data != null);
        expect(start!['elapsedSeconds'], 0);
        await tester.pump(const Duration(seconds: 5));

        await tester.tap(find.byIcon(Icons.stop_rounded));
        await tester.pump();

        final ended = await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null && data.containsKey('completedFully'),
        );
        expect(ended, isNotNull,
            reason: 'the kept marker must say the session ended');
        expect(ended!['id'], start['id']);
        expect(ended['elapsedSeconds'], greaterThanOrEqualTo(5),
            reason: 'recovery must not rebuild it from the start marker, '
                'whose 0 seconds it would drop');
        expect(ended['completedFully'], isFalse,
            reason: 'a countdown stopped early did not complete');
        expect(ended['endDate'], isNotNull);

        // A relaunch whose storage works recovers it as it ended.
        final relaunched =
            await tester.runAsync(() => _makeAndInit(tmpDir.path));
        final recovered =
            relaunched!.sessions.where((s) => s.id == start['id']);
        expect(recovered, hasLength(1));
        expect(recovered.single.duration, greaterThanOrEqualTo(5));

        await tester.pump(const Duration(seconds: 4));
      },
    );

    testWidgets(
      '23. if storing the finished session fails, the in-progress marker '
      'stays so start-up recovery can still bring it back',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();
        await tester.tap(find.text('Begin'));
        await tester.pump(const Duration(seconds: 2));
        await _expectMarkerWritten(tester, markerPath);

        await tester.tap(find.byIcon(Icons.stop_rounded));
        await tester.pump();

        await _waitForCondition(tester, () => storage.saveAttempts > 0);
        expect(storage.saveAttempts, greaterThan(0),
            reason: 'stopping must try to store the session right away');
        // Give a wrongly-ordered clear time to land before checking.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pump();

        final marker = await tester.runAsync(() => _readMarkerFile(markerPath));
        expect(marker, isNotNull,
            reason: 'the marker is the only copy of the session left, so it '
                'must not be cleared when the session write failed');

        await tester.pump(const Duration(seconds: 4));
      },
    );
  });

  group('HomeScreen – a slow session write and the next session\'s marker '
      '(issue #218 codex review)', () {
    late Directory tmpDir;
    late _GatedSaveStorageService storage;
    late AppState appState;
    late String markerPath;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      markerPath = '${tmpDir.path}/in_progress_session.json';
      storage = _GatedSaveStorageService(tmpDir.path);
      appState = await _makeAndInitWithStorage(storage);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
      '24. a slow write of a finished session does not clear the marker of '
      'a session started after it',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();

        // Session 1 starts, then ends while its session write is held.
        await tester.tap(find.text('Begin'));
        await tester.pump(const Duration(seconds: 2));
        final first = await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null,
        );
        final firstId = first!['id'];
        final gate = Completer<void>();
        storage.gate = gate;
        await tester.tap(find.byIcon(Icons.stop_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        // Back out of Session Complete and start session 2 at once.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Begin'), findsOneWidget);
        await tester.tap(find.text('Begin'));
        await tester.pump(const Duration(seconds: 2));

        // Session 2's marker waits for session 1's store to settle: until
        // then, the marker may be the only copy of session 1 (a deliberate
        // trade-off, see HomeScreen._previousSessionSettled). Polls for a
        // while, so a marker write that wrongly goes ahead would land.
        await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null && data['id'] != firstId,
          timeout: const Duration(seconds: 1),
        );
        final whileHeld =
            await tester.runAsync(() => _readMarkerFile(markerPath));
        expect(whileHeld?['id'], firstId,
            reason: 'session 1\'s marker must stay while its store is '
                'still in progress');

        // Session 1's write now lands.
        final savesBefore = storage.completedSaves;
        gate.complete();
        await _waitForCondition(
          tester,
          () => storage.completedSaves > savesBefore,
        );

        final second = await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null && data['id'] != firstId,
        );
        // Give a wrongly-ordered clear time to land before checking again.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pump();
        final after =
            await tester.runAsync(() => _readMarkerFile(markerPath));

        expect(second, isNotNull,
            reason: 'session 2 must have written its own marker');
        expect(after, isNotNull,
            reason: 'session 1\'s late clear must not delete the marker of '
                'session 2, which is still running');
        expect(after!['id'], second!['id']);
        expect(appState.sessions.where((s) => s.id == firstId), hasLength(1));
      },
    );
  });

  group('HomeScreen – retrying a session whose first store failed '
      '(issue #218 code review)', () {
    late Directory tmpDir;
    late String markerPath;
    late _FailFirstSavesStorageService storage;
    late AppState appState;

    // Storage I/O stays in setUp (see _makeAndInit); each test sets how many
    // session writes fail.
    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      markerPath = '${tmpDir.path}/in_progress_session.json';
      storage = _FailFirstSavesStorageService(tmpDir.path, failures: 0);
      appState = await _makeAndInitWithStorage(storage);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    Future<String> beginAndStop(WidgetTester tester) async {
      await tester.pumpWidget(_testApp(appState));
      await tester.pump();
      await tester.tap(find.text('Begin'));
      await tester.pump(const Duration(seconds: 2));
      final marker =
          await _waitForMarker(tester, markerPath, (data) => data != null);
      await tester.tap(find.byIcon(Icons.stop_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      return marker!['id'] as String;
    }

    testWidgets(
      '25. Back on Session Complete retries a failed store, then clears the '
      'marker',
      (tester) async {
        storage.failures = 1;
        final id = await beginAndStop(tester);
        await _waitForCondition(tester, () => storage.attempts >= 1);

        await tester.binding.handlePopRoute();
        await tester.pump();
        await _waitForCondition(
          tester,
          () => appState.sessions.any((s) => s.id == id),
        );

        expect(appState.sessions.where((s) => s.id == id), hasLength(1),
            reason: 'leaving Session Complete must retry the failed store; '
                'otherwise the next session\'s marker replaces the only copy');
        await _expectMarkerCleared(tester, markerPath);
      },
    );

    testWidgets(
      '26. once Session Notes stores a session whose earlier stores failed, '
      'its kept marker is cleared',
      (tester) async {
        // Fails the store when the sit ends and the retry when Session Notes
        // opens; Skip's write is the first to land.
        storage.failures = 2;
        final id = await beginAndStop(tester);

        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(find.byType(NotesScreen), findsOneWidget);
        await _waitForCondition(tester, () => storage.attempts >= 2);
        expect(appState.sessions.where((s) => s.id == id), isEmpty);

        await tester.tap(find.text('Skip'));
        await tester.pump();
        await _waitForCondition(
          tester,
          () => appState.sessions.any((s) => s.id == id),
        );

        expect(appState.sessions.where((s) => s.id == id), hasLength(1));
        await _expectMarkerCleared(tester, markerPath);
      },
    );

    testWidgets(
      '27. starting the next session stores a finished session whose stores '
      'failed before its marker is replaced',
      (tester) async {
        // Fails the store when the sit ends and the retry on Back.
        storage.failures = 2;
        final firstId = await beginAndStop(tester);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await _waitForCondition(tester, () => storage.attempts >= 2);
        expect(appState.sessions.where((s) => s.id == firstId), isEmpty);

        await tester.tap(find.text('Begin'));
        await tester.pump();
        await _waitForCondition(
          tester,
          () => appState.sessions.any((s) => s.id == firstId),
        );
        final second = await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null && data['id'] != firstId,
        );

        expect(appState.sessions.where((s) => s.id == firstId), hasLength(1),
            reason: 'the next session\'s marker replaces the only copy of '
                'the finished session, so it must be stored first');
        expect(second?['id'], isNot(firstId));
      },
    );

    testWidgets(
      '28. a session stored by Session Notes after failed stores, then '
      'deleted, does not come back when the next session starts',
      (tester) async {
        // Fails the store when the sit ends and the retry when Notes opens.
        storage.failures = 2;
        final id = await beginAndStop(tester);
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        await _waitForCondition(tester, () => storage.attempts >= 2);

        await tester.tap(find.text('Skip'));
        await tester.pump();
        await _waitForCondition(
          tester,
          () => appState.sessions.any((s) => s.id == id),
        );
        await _expectMarkerCleared(tester, markerPath);
        await tester.pumpAndSettle();

        await tester.runAsync(() => appState.deleteSessions([id]));
        expect(appState.sessions.where((s) => s.id == id), isEmpty);

        await tester.tap(find.text('Begin'));
        await tester.pump();
        await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null && data['id'] != id,
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pump();

        expect(appState.sessions.where((s) => s.id == id), isEmpty,
            reason: 'a deleted session must not be stored again by a retry');
      },
    );
  });

  group('HomeScreen – a slow store that fails after the next session has '
      'started (issue #218 code review)', () {
    late Directory tmpDir;
    late _GatedFailingSaveStorageService storage;
    late AppState appState;
    late String markerPath;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      markerPath = '${tmpDir.path}/in_progress_session.json';
      storage = _GatedFailingSaveStorageService(tmpDir.path);
      appState = await _makeAndInitWithStorage(storage);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
      '30. the ended session is kept, then stored, even if its store fails '
      'only after the next session has started',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();
        await tester.tap(find.text('Begin'));
        await tester.pump(const Duration(seconds: 2));
        final first =
            await _waitForMarker(tester, markerPath, (data) => data != null);
        final firstId = first!['id'];

        final gate = Completer<void>();
        storage
          ..gate = gate
          ..failHeld = true;
        await tester.tap(find.byIcon(Icons.stop_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        // Leave Session Complete and start the next session while the
        // first session's store is still pending.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Begin'));
        await tester.pump(const Duration(seconds: 2));

        // Now the first store fails. Its retry (no gate any more) works.
        gate.complete();
        await _waitForCondition(
          tester,
          () => appState.sessions.any((s) => s.id == firstId),
        );
        final second = await _waitForMarker(
          tester,
          markerPath,
          (data) => data != null && data['id'] != firstId,
        );

        expect(appState.sessions.where((s) => s.id == firstId), hasLength(1),
            reason: 'a single failed store must not lose the session because '
                'the next session\'s marker replaced its marker first');
        expect(second?['id'], isNot(firstId),
            reason: 'the next session must get its marker once the first '
                'session\'s store has settled');
      },
    );
  });

  group('HomeScreen – a session that ends while the previous one is still '
      'settling (issue #218 code review)', () {
    late Directory tmpDir;
    late _GatedClearStorageService storage;
    late AppState appState;
    late String markerPath;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_test_');
      markerPath = '${tmpDir.path}/in_progress_session.json';
      storage = _GatedClearStorageService(tmpDir.path);
      appState = await _makeAndInitWithStorage(storage);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
      '31. a short session ended while the previous marker clear is slow '
      'leaves no stale marker behind',
      (tester) async {
        await tester.pumpWidget(_testApp(appState));
        await tester.pump();

        // Session 1: its marker clear is held.
        await tester.tap(find.text('Begin'));
        await tester.pump(const Duration(seconds: 2));
        await _expectMarkerWritten(tester, markerPath);
        final gate = Completer<void>();
        storage.gate = gate;
        await tester.tap(find.byIcon(Icons.stop_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        // Session 2 starts and ends while session 1 is still settling.
        await tester.tap(find.text('Begin'));
        await tester.pump(const Duration(seconds: 2));
        await tester.tap(find.byIcon(Icons.stop_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        await _waitForCondition(tester, () => appState.sessions.length == 2);
        expect(appState.sessions, hasLength(2));

        gate.complete();
        // Let every queued marker op (session 1's clear, session 2's held
        // saves and its clear) run to the end.
        final until = DateTime.now().add(const Duration(milliseconds: 1500));
        while (DateTime.now().isBefore(until)) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump();
        }
        final marker =
            await tester.runAsync(() => _readMarkerFile(markerPath));

        expect(marker, isNull,
            reason: 'session 2 is stored, so its marker must not be left on '
                'disk, where recovery would bring it back after a delete');
        await tester.pump(const Duration(seconds: 4));
      },
    );
  });

  group('HomeScreen – daily quote follows the date (issue #224)', () {
    late Directory tmpDir;
    late AppState appState;
    late DateTime now;
    var notified = 0;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_home_quote_test_');
      now = DateTime(2026, 3, 1, 22);
      final storage = StorageService.withBasePath(tmpDir.path);
      await storage.saveUserQuotes([
        for (var i = 0; i < 20; i++)
          QuoteModel(
            id: 'q$i',
            source: 'personal',
            reference: '',
            originalText: 'text $i',
            translation: 'translation $i',
            userAdded: true,
          ),
      ]);
      appState = AppState(
        storageService: storage,
        quoteService: QuoteService(storage, clock: () => now),
        audioService: AudioService.withPlayers(
          bellPlayer: _FakeAudioPlayer(),
          musicPlayer: _FakeAudioPlayer(),
          sessionFactory: () async => _FakeAudioSession(),
        ),
        statsService: const StatsService(),
      );
      await appState.initialize();
      notified = 0;
      appState.addListener(() => notified++);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    QuoteModel? shownQuote(WidgetTester tester) =>
        tester.widget<QuoteCard>(find.byType(QuoteCard)).quote;

    testWidgets('resuming on the same day keeps the quote', (tester) async {
      await tester.pumpWidget(_testApp(appState));
      await tester.pump();
      final before = shownQuote(tester);

      now = DateTime(2026, 3, 1, 23, 59);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(shownQuote(tester), before);
      expect(notified, 0, reason: 'nothing changed, so no rebuild is needed');
    });

    testWidgets('resuming after midnight shows the new day\'s quote',
        (tester) async {
      await tester.pumpWidget(_testApp(appState));
      await tester.pump();
      final before = shownQuote(tester)!;

      // Move to the first following day whose quote differs.
      var day = 2;
      do {
        now = DateTime(2026, 3, day++, 7);
      } while (appState.quoteService.pickFor(now)?.id == before.id);
      final expected = appState.quoteService.pickFor(now);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(shownQuote(tester), expected);
      expect(notified, greaterThan(0));
    });
  });
}
