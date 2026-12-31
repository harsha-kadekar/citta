import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/config_model.dart';
import '../models/session_model.dart';
import '../services/audio_service.dart';
import '../services/custom_audio_store.dart';
import '../services/quote_service.dart';
import '../services/storage_service.dart';
import 'session_recovery_service.dart';

class BootstrapResult {
  final ConfigModel config;
  final List<SessionModel> sessions;

  /// True when encryption is enabled but this run couldn't unlock the
  /// master key from the secure-storage cache (see
  /// [StorageService.tryUnlockWithCachedKey]) — e.g. a fresh reinstall, a
  /// new device, or a manually cleared cache. [sessions] is empty in this
  /// case: [AppBootstrapper.run] never attempts to read the encrypted
  /// `sessions.json` while locked. The caller (`AppState`/`AppRoot`) is
  /// expected to show an unlock screen and, on success, call
  /// [AppBootstrapper.loadUnlockedSessions] to load the sessions this run
  /// skipped.
  final bool needsUnlock;

  const BootstrapResult({
    required this.config,
    required this.sessions,
    this.needsUnlock = false,
  });
}

/// Runs the app's startup sequence: loads persisted config and sessions,
/// initializes the quote/audio services, and recovers any session left
/// in-progress by a previous, interrupted run.
class AppBootstrapper {
  final SessionRecoveryService sessionRecoveryService;

  const AppBootstrapper({
    this.sessionRecoveryService = const SessionRecoveryService(),
  });

  Future<BootstrapResult> run({
    required StorageService storageService,
    required QuoteService quoteService,
    required AudioService audioService,
    CustomAudioStore? customAudioStore,
  }) async {
    final config = await _keepCustomAudio(
      storageService,
      customAudioStore ?? CustomAudioStore(() => storageService.basePath),
      await storageService.loadConfig(),
    );
    // Fire-and-forget: clears export/import copies left in the cache
    // (issue #222) without delaying startup. It runs after the custom audio
    // move above, and only ever deletes JSON files, so a custom bell still
    // in cache/file_picker/ is never touched. Never throws on its own; the
    // catchError is a second guard.
    unawaited(storageService.sweepExportCacheFiles().catchError((_) {}));
    await storageService.tryUnlockWithCachedKey();
    final needsUnlock =
        await storageService.isEncryptionEnabled && !storageService.isUnlocked;

    var sessions = <SessionModel>[];
    if (!needsUnlock) {
      sessions = await loadUnlockedSessions(storageService);
    }

    await quoteService.initialize(enabledSources: config.quoteSources);
    await audioService.init();
    // Fire-and-forget — a real bell takes over from it.
    audioService.warmUp(config.bellEnd, fallback: ConfigModel.defaultBellEnd);

    return BootstrapResult(
      config: config,
      sessions: sessions,
      needsUnlock: needsUnlock,
    );
  }

  /// Moves custom audio files that version 0.4.1 left in the app's cache
  /// into [store] and saves the new paths (issue #220). Best effort: on
  /// failure, startup goes on with [config].
  ///
  /// It doesn't prune the store: if config.json was corrupt, [config] holds
  /// defaults, and pruning against them would delete every file the lost
  /// config used. Unused files go at the next bell or music change.
  Future<ConfigModel> _keepCustomAudio(
    StorageService storageService,
    CustomAudioStore store,
    ConfigModel config,
  ) async {
    try {
      final adopted = await store.adoptExternalFiles(config);
      if (adopted != config) {
        await storageService
            .runExclusive(() => storageService.saveConfig(adopted));
        store.markSaved(adopted);
        config = adopted;
      }
    } catch (e) {
      debugPrint('AppBootstrapper: keeping custom audio failed: $e');
    }
    return config;
  }

  /// Loads sessions and recovers any in-progress marker, for use once
  /// [storageService] is known to be readable — either because encryption
  /// isn't enabled, or because it has just been unlocked. Callers must not
  /// invoke this while [BootstrapResult.needsUnlock] is (or would be) true:
  /// [StorageService.loadSessions] throws [StorageLockedException] against
  /// locked, encrypted data.
  Future<List<SessionModel>> loadUnlockedSessions(
    StorageService storageService,
  ) async {
    var sessions =
        List<SessionModel>.unmodifiable(await storageService.loadSessions());
    try {
      sessions = await sessionRecoveryService.recover(storageService, sessions);
    } catch (_) {
      await storageService.clearInProgressSession().catchError((_) {});
    }
    return sessions;
  }
}
