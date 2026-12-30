import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:audio_session/audio_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:citta/models/session_model.dart';
import 'package:citta/models/timer_mode.dart';
import 'package:citta/providers/app_state.dart';
import 'package:citta/services/audio_service.dart';
import 'package:citta/services/quote_service.dart';
import 'package:citta/services/stats_service.dart';
import 'package:citta/services/storage_service.dart';
import 'package:just_audio/just_audio.dart';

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

/// Holds every [saveInProgressSession] call until [gate] completes, while a
/// gate is set — a slow marker write.
class _GatedMarkerStorageService extends StorageService {
  _GatedMarkerStorageService(super.basePath) : super.withBasePath();
  Completer<void>? gate;

  @override
  Future<void> saveInProgressSession({
    required String id,
    required DateTime startDate,
    required int elapsedSeconds,
    required String timerMode,
    required int targetDuration,
    bool? completedFully,
    DateTime? endDate,
  }) async {
    final pending = gate;
    if (pending != null) await pending.future;
    return super.saveInProgressSession(
      id: id,
      startDate: startDate,
      elapsedSeconds: elapsedSeconds,
      timerMode: timerMode,
      targetDuration: targetDuration,
      completedFully: completedFully,
      endDate: endDate,
    );
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Future<AppState> _makeAndInit(String basePath, {StorageService? storage}) async {
  storage ??= StorageService.withBasePath(basePath);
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

Future<void> _writeInProgressMarker(
  String basePath, {
  required String id,
  required int elapsedSeconds,
  String timerMode = 'countdown',
  int targetDuration = 1200,
}) async {
  final path = '$basePath/in_progress_session.json';
  final json = jsonEncode({
    'id': id,
    'startDate': DateTime.utc(2024, 6, 15, 8, 0).toIso8601String(),
    'elapsedSeconds': elapsedSeconds,
    'timerMode': timerMode,
    'targetDuration': targetDuration,
  });
  await File(path).writeAsString(json);
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('AppState — interrupted session recovery', () {
    late Directory tmpDir;
    late StorageService storage;

    setUp(() {
      tmpDir = Directory.systemTemp.createTempSync('citta_interrupted_test_');
      storage = StorageService.withBasePath(tmpDir.path);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    test('1. initialize with no marker starts with zero sessions', () async {
      final appState = await _makeAndInit(tmpDir.path);
      expect(appState.sessions, isEmpty);
    });

    test(
      '2. initialize with marker (elapsed > 0) adds one incomplete session and clears marker',
      () async {
        await _writeInProgressMarker(
          tmpDir.path,
          id: 'interrupted-1',
          elapsedSeconds: 300,
          timerMode: 'countdown',
        );

        final appState = await _makeAndInit(tmpDir.path);

        expect(appState.sessions.length, 1);
        final recovered = appState.sessions.first;
        expect(recovered.id, 'interrupted-1');
        expect(recovered.duration, 300);
        expect(recovered.timerMode, TimerMode.countdown);
        expect(recovered.completedFully, isFalse);

        // Marker must be cleared after recovery
        expect(await storage.loadInProgressSession(), isNull);
      },
    );

    test(
      '3. initialize with marker (elapsed == 0) discards the session but still clears the marker',
      () async {
        await _writeInProgressMarker(
          tmpDir.path,
          id: 'zero-elapsed',
          elapsedSeconds: 0,
        );

        final appState = await _makeAndInit(tmpDir.path);

        expect(appState.sessions, isEmpty,
            reason: 'zero-elapsed interrupted session must not be added to history');
        expect(await storage.loadInProgressSession(), isNull,
            reason: 'marker must still be cleared even when session is discarded');
      },
    );

    test(
      '4. initialize with corrupt marker does not crash — no session added',
      () async {
        final path = '${tmpDir.path}/in_progress_session.json';
        await File(path).writeAsString('this is not json');

        final appState = await _makeAndInit(tmpDir.path);

        expect(appState.sessions, isEmpty);
      },
    );

    test(
      '5. recovered session is persisted to sessions.json so a second init sees it',
      () async {
        await _writeInProgressMarker(
          tmpDir.path,
          id: 'persisted-session',
          elapsedSeconds: 600,
        );

        await _makeAndInit(tmpDir.path);

        // Initialize again — simulates second cold launch
        final appState2 = await _makeAndInit(tmpDir.path);
        expect(appState2.sessions.length, 1);
        expect(appState2.sessions.first.id, 'persisted-session');
      },
    );

    test(
      '6. existing sessions are preserved alongside recovered session',
      () async {
        // Pre-write one existing session
        await storage.saveSessions([
          SessionModel(
            id: 'prior-session',
            date: DateTime.utc(2024, 6, 1),
            duration: 900,
            timerMode: TimerMode.stopwatch,
          ),
        ]);

        await _writeInProgressMarker(
          tmpDir.path,
          id: 'interrupted-2',
          elapsedSeconds: 120,
        );

        final appState = await _makeAndInit(tmpDir.path);

        expect(appState.sessions.length, 2);
        final ids = appState.sessions.map((s) => s.id).toSet();
        expect(ids, containsAll(['prior-session', 'interrupted-2']));
      },
    );

    test(
      '7. initialize with marker whose id field is null does not crash — isLoading becomes false',
      () async {
        final path = '${tmpDir.path}/in_progress_session.json';
        await File(path).writeAsString(jsonEncode({
          'id': null,
          'startDate': DateTime.utc(2024, 6, 15).toIso8601String(),
          'elapsedSeconds': 300,
          'timerMode': 'countdown',
          'targetDuration': 1200,
        }));

        final appState = await _makeAndInit(tmpDir.path);

        expect(appState.isLoading, isFalse);
        expect(appState.sessions, isEmpty);
      },
    );

    test(
      '8. initialize with marker whose id matches an existing session does not create a duplicate',
      () async {
        await storage.saveSessions([
          SessionModel(
            id: 'already-saved',
            date: DateTime.utc(2024, 6, 14),
            duration: 600,
            timerMode: TimerMode.countdown,
          ),
        ]);

        await _writeInProgressMarker(
          tmpDir.path,
          id: 'already-saved',
          elapsedSeconds: 300,
        );

        final appState = await _makeAndInit(tmpDir.path);

        expect(appState.sessions.length, 1,
            reason: 'should not create duplicate when id already in sessions');
        expect(appState.sessions.first.id, 'already-saved');
      },
    );
  });

  group('AppState — saveInProgressSession / clearInProgressSession', () {
    late Directory tmpDir;
    late StorageService storage;

    setUp(() {
      tmpDir = Directory.systemTemp.createTempSync('citta_inprogress_test_');
      storage = StorageService.withBasePath(tmpDir.path);
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    test('7. saveInProgressSession writes a marker readable by StorageService',
        () async {
      final appState = await _makeAndInit(tmpDir.path);

      await appState.saveInProgressSession(
        id: 'test-id',
        startDate: DateTime.utc(2024, 6, 15),
        elapsedSeconds: 450,
        timerMode: TimerMode.stopwatch,
        targetDuration: 0,
      );

      final data = await storage.loadInProgressSession();
      expect(data, isNotNull);
      expect(data!['id'], 'test-id');
      expect(data['elapsedSeconds'], 450);
      expect(data['timerMode'], 'stopwatch');
    });

    test('8. clearInProgressSession removes the marker', () async {
      final appState = await _makeAndInit(tmpDir.path);

      await appState.saveInProgressSession(
        id: 'to-clear',
        startDate: DateTime.utc(2024, 6, 15),
        elapsedSeconds: 100,
        timerMode: TimerMode.countdown,
        targetDuration: 600,
      );

      await appState.clearInProgressSession();

      expect(await storage.loadInProgressSession(), isNull);
    });

    // Issue #218: a late clear for a finished session must never delete the
    // marker of a session started after it.
    test('9. clearInProgressSessionFor clears a marker with that id', () async {
      final appState = await _makeAndInit(tmpDir.path);
      await _writeInProgressMarker(tmpDir.path, id: 'finished', elapsedSeconds: 60);

      await appState.clearInProgressSessionFor('finished');

      expect(await storage.loadInProgressSession(), isNull);
    });

    test('10. clearInProgressSessionFor keeps a marker with another id',
        () async {
      final appState = await _makeAndInit(tmpDir.path);
      await _writeInProgressMarker(tmpDir.path, id: 'running', elapsedSeconds: 5);

      await appState.clearInProgressSessionFor('finished');

      final data = await storage.loadInProgressSession();
      expect(data, isNotNull,
          reason: 'the marker belongs to another session and must stay');
      expect(data!['id'], 'running');
    });

    test('11. clearInProgressSessionFor with no marker does nothing', () async {
      final appState = await _makeAndInit(tmpDir.path);

      await appState.clearInProgressSessionFor('finished');

      expect(await storage.loadInProgressSession(), isNull);
    });

    test(
        '12. a clear made while a marker save is still writing runs after '
        'it, so the save cannot bring the marker back', () async {
      final gated = _GatedMarkerStorageService(tmpDir.path);
      final appState = await _makeAndInit(tmpDir.path, storage: gated);
      final gate = Completer<void>();
      gated.gate = gate;

      // e.g. a pause checkpoint still in flight when Session Notes clears.
      final save = appState.saveInProgressSession(
        id: 'finished',
        startDate: DateTime.utc(2024, 6, 15),
        elapsedSeconds: 60,
        timerMode: TimerMode.countdown,
        targetDuration: 600,
      );
      final clear = appState.clearInProgressSessionFor('finished');
      gate.complete();
      await Future.wait([save, clear]);

      expect(await storage.loadInProgressSession(), isNull,
          reason: 'marker ops must run in the order they were made');
    });

    SessionModel ended(String id) => SessionModel(
          id: id,
          date: DateTime.utc(2024, 6, 15, 8, 20),
          duration: 1200,
          timerMode: TimerMode.countdown,
          completedFully: true,
        );

    test(
        '13. markInProgressSessionFinished writes an ended marker even when '
        'none is on disk', () async {
      final appState = await _makeAndInit(tmpDir.path);

      await appState.markInProgressSessionFinished(
        ended('lost-start'),
        startDate: DateTime.utc(2024, 6, 15, 8),
        targetDuration: 1200,
      );

      final data = await storage.loadInProgressSession();
      expect(data, isNotNull,
          reason: 'with no start marker on disk, the ended marker is the '
              'only copy of a session whose store failed');
      expect(data!['id'], 'lost-start');
      expect(data['elapsedSeconds'], 1200);
      expect(data['completedFully'], isTrue);
    });

    test('14. markInProgressSessionFinished leaves another session\'s marker',
        () async {
      final appState = await _makeAndInit(tmpDir.path);
      await _writeInProgressMarker(tmpDir.path, id: 'running', elapsedSeconds: 5);

      await appState.markInProgressSessionFinished(
        ended('finished'),
        startDate: DateTime.utc(2024, 6, 15, 8),
        targetDuration: 1200,
      );

      final data = await storage.loadInProgressSession();
      expect(data!['id'], 'running');
      expect(data.containsKey('completedFully'), isFalse);
    });
  });
}
