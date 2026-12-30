import 'dart:async';
import 'dart:io';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';

import 'package:citta/l10n/app_localizations.dart';
import 'package:citta/models/config_model.dart';
import 'package:citta/models/session_model.dart';
import 'package:citta/models/timer_mode.dart';
import 'package:citta/providers/app_state.dart';
import 'package:citta/screens/notes_screen.dart';
import 'package:citta/services/audio_service.dart';
import 'package:citta/services/quote_service.dart';
import 'package:citta/services/stats_service.dart';
import 'package:citta/services/storage_service.dart';
import 'package:citta/widgets/tag_chip.dart';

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

Future<AppState> _makeAndInit(
  String basePath, {
  ConfigModel? initialConfig,
  StorageService? storageService,
}) async {
  final storage = storageService ?? StorageService.withBasePath(basePath);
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

SessionModel _pendingSession() => SessionModel(
      id: 'pending-1',
      date: DateTime.utc(2024, 6, 1),
      duration: 600,
      timerMode: TimerMode.countdown,
      completedFully: true,
    );

/// Polls [appState.sessions] until a session with [id] appears or [timeout]
/// elapses. addSession performs real file I/O triggered fire-and-forget by a
/// button tap, so a fixed delay before checking is prone to flaking; polling
/// waits only as long as needed.
Future<void> _waitForSession(
  WidgetTester tester,
  AppState appState,
  String id, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!appState.sessions.any((s) => s.id == id)) {
    if (DateTime.now().isAfter(deadline)) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

Widget _testApp(AppState appState, SessionModel session) =>
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: NotesScreen(session: session),
      ),
    );

/// Hosts [NotesScreen] above a plain home route, so a system Back on the
/// notes screen has somewhere to pop to (as in the app, where Home sits
/// below it) instead of closing the app.
Widget _hostApp(
  AppState appState,
  SessionModel session, {
  GlobalKey<NavigatorState>? navigatorKey,
}) =>
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: MaterialApp(
        navigatorKey: navigatorKey,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => NotesScreen(session: session),
                  ),
                ),
                child: const Text('open notes'),
              ),
            ),
          ),
        ),
      ),
    );

/// Opens the notes screen from [_hostApp]'s home route.
Future<void> _openNotes(WidgetTester tester) async {
  await tester.tap(find.text('open notes'));
  await tester.pumpAndSettle();
  expect(find.byType(NotesScreen), findsOneWidget);
}

/// Polls until [predicate] holds or [timeout] elapses, draining real I/O
/// between pumps (see [_waitForSession]). Each pump also moves fake time on,
/// so a route's pop transition can finish while waiting.
Future<void> _waitFor(
  WidgetTester tester,
  bool Function() predicate, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!predicate()) {
    if (DateTime.now().isAfter(deadline)) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('NotesScreen — tag selection', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_notes_test_');
      appState = await _makeAndInit(
        tmpDir.path,
        initialConfig: ConfigModel(tags: ['calm', 'deep']),
      );
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('1. available tags render as SelectableTagChip widgets',
        (tester) async {
      await tester.pumpWidget(_testApp(appState, _pendingSession()));
      await tester.pump();

      expect(find.byType(SelectableTagChip), findsNWidgets(2));
      expect(find.text('calm'), findsOneWidget);
      expect(find.text('deep'), findsOneWidget);
    });

    testWidgets('2. tapping a tag then saving stores it on the session',
        (tester) async {
      await tester.pumpWidget(_testApp(appState, _pendingSession()));
      await tester.pump();

      await tester.tap(find.text('calm'));
      await tester.pump();

      await tester.ensureVisible(find.text('Save'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await _waitForSession(tester, appState, 'pending-1');

      final saved = appState.sessions.firstWhere((s) => s.id == 'pending-1');
      expect(saved.tags, ['calm'],
          reason: 'selecting a tag chip and saving must persist it on the session');
    });
  });

  // Issue #218: Home stores the session as soon as the sit ends, so by the
  // time Session Notes is open the session is already saved. Save and Skip
  // update that stored copy; Back keeps it, asking first if a typed note or
  // selected tags would be lost.
  group('NotesScreen — session already stored when the sit ended (issue #218)',
      () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_notes_test_');
      appState = await _makeAndInit(
        tmpDir.path,
        initialConfig: ConfigModel(tags: ['calm', 'deep']),
      );
      await appState.addSession(_pendingSession());
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    List<SessionModel> stored() =>
        appState.sessions.where((s) => s.id == 'pending-1').toList();

    testWidgets('3. Save adds the note and tags to the stored session, once',
        (tester) async {
      await tester.pumpWidget(_hostApp(appState, _pendingSession()));
      await _openNotes(tester);

      await tester.enterText(find.byType(TextField), 'steady breath');
      await tester.tap(find.text('calm'));
      await tester.pump();
      await tester.ensureVisible(find.text('Save'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await _waitFor(tester, () => find.byType(NotesScreen).evaluate().isEmpty);

      expect(find.byType(NotesScreen), findsNothing);
      expect(stored(), hasLength(1),
          reason: 'Save must update the stored session, not add a second one');
      expect(stored().single.notes, 'steady breath');
      expect(stored().single.tags, ['calm']);
      expect(appState.sessions, hasLength(1));
    });

    testWidgets('4. Skip keeps the stored session once, without notes',
        (tester) async {
      await tester.pumpWidget(_hostApp(appState, _pendingSession()));
      await _openNotes(tester);

      await tester.tap(find.text('Skip'));
      await _waitFor(tester, () => find.byType(NotesScreen).evaluate().isEmpty);

      expect(find.byType(NotesScreen), findsNothing);
      expect(stored(), hasLength(1),
          reason: 'Skip must not store the session a second time');
      expect(stored().single.notes, isNull);
      expect(stored().single.tags, isEmpty);
    });

    testWidgets(
        '5. Back with nothing typed leaves at once and keeps the session',
        (tester) async {
      await tester.pumpWidget(_hostApp(appState, _pendingSession()));
      await _openNotes(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing,
          reason: 'there is nothing to discard, so Back must not ask');
      expect(find.byType(NotesScreen), findsNothing);
      expect(stored(), hasLength(1));
      expect(stored().single.notes, isNull);
    });

    testWidgets(
        '6. Back with a typed note asks first; Keep editing stays on the note',
        (tester) async {
      await tester.pumpWidget(_hostApp(appState, _pendingSession()));
      await _openNotes(tester);

      await tester.enterText(find.byType(TextField), 'steady breath');
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget,
          reason: 'Back must ask before discarding a typed note');
      expect(find.byType(NotesScreen), findsOneWidget);

      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(NotesScreen), findsOneWidget,
          reason: 'Keep editing must stay on Session Notes');
      expect(find.text('steady breath'), findsOneWidget,
          reason: 'the typed note must still be there');
      expect(stored(), hasLength(1));
    });

    testWidgets(
        '7. Back with a typed note, then Discard, leaves and keeps the session '
        'without the note', (tester) async {
      await tester.pumpWidget(_hostApp(appState, _pendingSession()));
      await _openNotes(tester);

      await tester.enterText(find.byType(TextField), 'steady breath');
      await tester.tap(find.text('calm'));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(NotesScreen), findsNothing,
          reason: 'Discard must leave Session Notes');
      expect(stored(), hasLength(1),
          reason: 'the session itself must survive Discard');
      expect(stored().single.notes, isNull);
      expect(stored().single.tags, isEmpty);
    });

    testWidgets('8. Back with only a tag selected also asks first',
        (tester) async {
      await tester.pumpWidget(_hostApp(appState, _pendingSession()));
      await _openNotes(tester);

      await tester.tap(find.text('deep'));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.byType(NotesScreen), findsOneWidget);
    });
  });

  group('NotesScreen — session not stored yet', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_notes_test_');
      appState = await _makeAndInit(tmpDir.path);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
        '9. Save still stores the session once if the first save never landed',
        (tester) async {
      await tester.pumpWidget(_hostApp(appState, _pendingSession()));
      await _openNotes(tester);

      await tester.ensureVisible(find.text('Save'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await _waitForSession(tester, appState, 'pending-1');

      expect(appState.sessions.where((s) => s.id == 'pending-1'),
          hasLength(1));
    });

    // The store when the sit ended failed: leaving by Back must still keep
    // the session (code review on issue #218).
    testWidgets('10. Back with nothing typed stores the session, once',
        (tester) async {
      await tester.pumpWidget(_hostApp(appState, _pendingSession()));
      await _openNotes(tester);

      await tester.binding.handlePopRoute();
      await tester.pump();
      await _waitForSession(tester, appState, 'pending-1');
      await tester.pumpAndSettle();

      expect(find.byType(NotesScreen), findsNothing);
      final kept = appState.sessions.where((s) => s.id == 'pending-1');
      expect(kept, hasLength(1));
      expect(kept.single.notes, isNull);
    });

    testWidgets('11. Back, then Discard, stores the session without the note',
        (tester) async {
      await tester.pumpWidget(_hostApp(appState, _pendingSession()));
      await _openNotes(tester);

      await tester.enterText(find.byType(TextField), 'steady breath');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pump();
      await _waitForSession(tester, appState, 'pending-1');
      await tester.pumpAndSettle();

      expect(find.byType(NotesScreen), findsNothing);
      final kept = appState.sessions.where((s) => s.id == 'pending-1');
      expect(kept, hasLength(1));
      expect(kept.single.notes, isNull);
    });
  });

  group('NotesScreen — Back while Save is still writing (issue #218)', () {
    late Directory tmpDir;
    late _GatedSaveStorageService storage;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_notes_test_');
      storage = _GatedSaveStorageService(tmpDir.path);
      appState = await _makeAndInit(tmpDir.path, storageService: storage);
      await appState.addSession(_pendingSession());
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets(
        '12. Back during a slow Save is ignored, and Save then leaves the '
        'screen', (tester) async {
      await tester.pumpWidget(_hostApp(appState, _pendingSession()));
      await _openNotes(tester);

      await tester.enterText(find.byType(TextField), 'steady breath');
      await tester.pump();
      final gate = Completer<void>();
      storage.gate = gate;
      await tester.ensureVisible(find.text('Save'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing,
          reason: 'a discard dialog opened now would take the pop Save '
              'makes when its write finishes, stranding the user here');

      gate.complete();
      await _waitFor(tester, () => find.byType(NotesScreen).evaluate().isEmpty);

      expect(find.byType(NotesScreen), findsNothing,
          reason: 'Save must still close Session Notes once its write lands');
      final kept = appState.sessions.where((s) => s.id == 'pending-1');
      expect(kept, hasLength(1));
      expect(kept.single.notes, 'steady breath');
    });

    testWidgets(
        '13. Back during a slow Skip with nothing entered is ignored, and '
        'Skip then closes only Session Notes', (tester) async {
      await tester.pumpWidget(_hostApp(appState, _pendingSession()));
      await _openNotes(tester);

      final gate = Completer<void>();
      storage.gate = gate;
      await tester.tap(find.text('Skip'));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pump();

      // Let Skip's write land while the screen's exit transition is still
      // running (fake time doesn't move here), which is when a second pop
      // would hit the route beneath it.
      final savesBefore = storage.completedSaves;
      gate.complete();
      final deadline = DateTime.now().add(const Duration(seconds: 5));
      while (storage.completedSaves == savesBefore &&
          DateTime.now().isBefore(deadline)) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(NotesScreen), findsNothing);
      expect(find.text('open notes'), findsOneWidget,
          reason: 'the screen below Session Notes must stay; a second pop '
              'would close it too');
      expect(appState.sessions.where((s) => s.id == 'pending-1'),
          hasLength(1));
    });

    testWidgets(
        '14. a route pushed over Session Notes during Save does not leave it '
        'stuck behind', (tester) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        _hostApp(appState, _pendingSession(), navigatorKey: navigatorKey),
      );
      await _openNotes(tester);

      final gate = Completer<void>();
      storage.gate = gate;
      await tester.tap(find.text('Skip'));
      await tester.pump();

      unawaited(navigatorKey.currentState!.push(MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('over notes')),
      )));
      await tester.pumpAndSettle();

      final savesBefore = storage.completedSaves;
      gate.complete();
      final deadline = DateTime.now().add(const Duration(seconds: 5));
      while (storage.completedSaves == savesBefore &&
          DateTime.now().isBefore(deadline)) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();

      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();

      expect(find.byType(NotesScreen), findsNothing,
          reason: 'Session Notes must be gone once its Skip has saved, not '
              'left behind with Back, Save and Skip all disabled');
      expect(find.text('open notes'), findsOneWidget);
    });
  });
}
