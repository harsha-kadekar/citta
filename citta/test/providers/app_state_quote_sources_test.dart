import 'dart:io';
import 'package:audio_session/audio_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:citta/models/app_language.dart';
import 'package:citta/models/config_model.dart';
import 'package:citta/models/quote_model.dart';
import 'package:citta/providers/app_state.dart';
import 'package:citta/services/audio_service.dart';
import 'package:citta/services/quote_service.dart';
import 'package:citta/services/stats_service.dart';
import 'package:citta/services/storage_service.dart';
import 'package:just_audio/just_audio.dart';

import '../support/fake_quotes_bundle.dart';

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

/// Fails every config save after [failSaves] is set, so tests can exercise
/// AppState's behavior when persisting a config change throws.
class _FailingSaveStorage extends StorageService {
  bool failSaves = false;

  _FailingSaveStorage(super.basePath) : super.withBasePath();

  @override
  Future<void> saveConfig(ConfigModel config) async {
    if (failSaves) throw const FileSystemException('disk full');
    return super.saveConfig(config);
  }
}

class _FakeAudioSession implements AudioSessionBase {
  @override Future<void> configure(AudioSessionConfiguration _) async {}
  @override Stream<AudioInterruptionEvent> get interruptionEventStream =>
      const Stream.empty();
}

/// Issue #139: a config change to quoteSources made while the app is running
/// must reach QuoteService, not just config.json.
void main() {
  late Directory tmpDir;
  late AppState appState;
  late _FailingSaveStorage storage;

  setUp(() async {
    tmpDir = Directory.systemTemp.createTempSync('citta_quote_sources_test_');
    storage = _FailingSaveStorage(tmpDir.path);
    await storage.saveConfig(ConfigModel(quoteSources: ['ramayana']));
    appState = AppState(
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
    await appState.initialize();
  });

  tearDown(() => tmpDir.deleteSync(recursive: true));

  test('mutateConfig changing quoteSources updates the quote filter', () async {
    expect(appState.quoteService.todayQuote!.source, 'ramayana');

    await appState
        .mutateConfig((c) => c.copyWith(quoteSources: ['mahabharata']));

    expect(appState.quoteService.enabledSources, ['mahabharata']);
    expect(appState.quoteService.todayQuote!.source, 'mahabharata');
  });

  test('updateConfig changing quoteSources updates the quote filter', () async {
    await appState.updateConfig(
        appState.config.copyWith(quoteSources: ['subhashita']));

    expect(appState.quoteService.enabledSources, ['subhashita']);
    expect(appState.quoteService.todayQuote!.source, 'subhashita');
  });

  test('a failed updateConfig save still keeps the quote filter in step with '
      'the in-memory config', () async {
    storage.failSaves = true;

    await expectLater(
      appState.updateConfig(
          appState.config.copyWith(quoteSources: ['subhashita'])),
      throwsA(isA<FileSystemException>()),
    );

    expect(appState.quoteService.enabledSources, appState.config.quoteSources);
  });

  test('a failed updateConfig save still notifies listeners of the new quote',
      () async {
    var notified = 0;
    appState.addListener(() => notified++);
    storage.failSaves = true;

    await expectLater(
      appState.updateConfig(
          appState.config.copyWith(quoteSources: ['subhashita'])),
      throwsA(isA<FileSystemException>()),
    );

    expect(appState.quoteService.todayQuote!.source, 'subhashita');
    expect(notified, greaterThan(0),
        reason: 'the quote changed, so the home screen must rebuild');
  });

  test('setLanguage re-syncs the quote filter with the config it reloads',
      () async {
    // A failed save leaves memory (and the filter) on ['subhashita'] while
    // disk still holds ['ramayana']; setLanguage then reloads from disk.
    storage.failSaves = true;
    await expectLater(
      appState.updateConfig(
          appState.config.copyWith(quoteSources: ['subhashita'])),
      throwsA(isA<FileSystemException>()),
    );
    storage.failSaves = false;

    await appState.setLanguage(AppLanguage.hindi);

    expect(appState.config.quoteSources, ['ramayana']);
    expect(appState.quoteService.enabledSources, ['ramayana']);
  });

  test('addTag re-syncs the quote filter with the config it reloads', () async {
    storage.failSaves = true;
    await expectLater(
      appState.updateConfig(
          appState.config.copyWith(quoteSources: ['subhashita'])),
      throwsA(isA<FileSystemException>()),
    );
    storage.failSaves = false;

    await appState.addTag('new-tag');

    expect(appState.config.quoteSources, ['ramayana']);
    expect(appState.quoteService.enabledSources, ['ramayana']);
  });

  test('addUserQuote notifies listeners so a newly selected quote is shown',
      () async {
    await appState.updateConfig(appState.config.copyWith(quoteSources: []));
    expect(appState.quoteService.todayQuote!.userAdded, isFalse,
        reason: 'empty-filter fallback shows a bundled quote');
    var notified = 0;
    appState.addListener(() => notified++);

    await appState.addUserQuote(const QuoteModel(
      id: 'mine',
      source: 'personal',
      reference: '',
      originalText: 'text',
      translation: 'translation',
      userAdded: true,
    ));

    expect(appState.quoteService.todayQuote!.id, 'mine');
    expect(notified, greaterThan(0));
  });
}
