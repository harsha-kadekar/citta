import 'package:flutter/widgets.dart';
import '../models/config_model.dart';
import '../models/session_model.dart';
import '../models/quote_model.dart';
import '../models/timer_mode.dart';
import '../models/app_language.dart';
import '../services/storage_service.dart';
import '../services/crypto_service.dart';
import '../services/quote_service.dart';
import '../services/audio_service.dart';
import '../services/custom_audio_store.dart';
import '../services/stats_service.dart';
import 'app_bootstrapper.dart';
import 'config_controller.dart';
import 'import_activity_tracker.dart';
import 'import_coordinator.dart';
import 'session_recovery_service.dart' show sessionFromMarker;
import 'session_repository.dart';

/// Thin `ChangeNotifier` facade over the app's persisted state. Bootstrap,
/// recovery, config mutation, session mutation, and import are each owned
/// by a focused collaborator (see `lib/providers/`); this class composes
/// them, exposes the API screens depend on, and is the sole place that
/// calls [notifyListeners].
class AppState extends ChangeNotifier {
  final StorageService storageService;
  final QuoteService quoteService;
  final AudioService audioService;
  final StatsService statsService;

  final AppBootstrapper _bootstrapper = const AppBootstrapper();

  /// Where the audio files picked for bells and background music are kept.
  late final CustomAudioStore customAudioStore =
      CustomAudioStore(() => storageService.basePath);
  late final ImportActivityTracker _importActivity;
  late final ConfigController _configController;
  late final SessionRepository _sessionRepository;
  late final ImportCoordinator _importCoordinator;

  bool _isLoading = true;
  bool _needsUnlock = false;

  AppState({
    required this.storageService,
    required this.quoteService,
    required this.audioService,
    required this.statsService,
  }) {
    _importActivity = ImportActivityTracker();
    _configController = ConfigController(
      storageService: storageService,
      importActivity: _importActivity,
    );
    _sessionRepository = SessionRepository(
      storageService: storageService,
      statsService: statsService,
    );
    _importCoordinator = ImportCoordinator(
      storageService: storageService,
      quoteService: quoteService,
      configController: _configController,
      sessionRepository: _sessionRepository,
      importActivity: _importActivity,
    );
  }

  ConfigModel get config => _configController.config;
  List<SessionModel> get sessions => _sessionRepository.sessions;
  List<SessionModel> get sortedSessions => _sessionRepository.sortedSessions;
  StatsResult get stats => _sessionRepository.stats;
  bool get isLoading => _isLoading;

  /// True when encryption is enabled and this run hasn't unlocked the
  /// master key yet — see [BootstrapResult.needsUnlock]. While true, no
  /// encrypted data has been read; [sessions] stays empty until
  /// [unlockWithPassword] or [unlockWithRecoveryKey] succeeds.
  bool get needsUnlock => _needsUnlock;

  Locale? get locale =>
      config.language == AppLanguage.system ? null : Locale(config.language.code);

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    final result = await _bootstrapper.run(
      storageService: storageService,
      quoteService: quoteService,
      audioService: audioService,
      customAudioStore: customAudioStore,
    );
    _configController.seed(result.config);
    _sessionRepository.seed(result.sessions);
    _needsUnlock = result.needsUnlock;

    _isLoading = false;
    notifyListeners();
  }

  // --- Unlock ---

  /// Attempts to unlock with [password]. On success, loads the sessions that
  /// were skipped at startup while [needsUnlock] was true, clears
  /// [needsUnlock], and notifies listeners. Returns whether the unlock
  /// succeeded either way.
  Future<bool> unlockWithPassword(String password) =>
      _unlock(() => storageService.unlockWithPassword(password));

  /// Attempts to unlock with [recoveryKey]. Otherwise identical to
  /// [unlockWithPassword].
  Future<bool> unlockWithRecoveryKey(String recoveryKey) =>
      _unlock(() => storageService.unlockWithRecoveryKey(recoveryKey));

  /// Tries [input] first as a password, then — only if that fails — as a
  /// recovery key, normalizing it (trimmed, uppercased) to match the
  /// all-uppercase alphabet [CryptoService.generateRecoveryKey] produces,
  /// so a hand-transcribed key still unlocks even if the user typed it in
  /// lowercase or with stray whitespace. The password attempt is left
  /// untouched — passwords are case- and whitespace-sensitive by design.
  ///
  /// This ordering is centralized here (rather than in each caller) so
  /// every unlock entry point gets the same "never reveal which form was
  /// attempted" guarantee: a caller only sees a single bool, whether the
  /// input turned out to be a password, a recovery key, or neither.
  Future<bool> unlockWithPasswordOrRecoveryKey(String input) async {
    if (await unlockWithPassword(input)) return true;
    return unlockWithRecoveryKey(
      CryptoService.normalizeRecoveryKeyInput(input),
    );
  }

  Future<bool> _unlock(Future<bool> Function() attempt) async {
    final unlocked = await attempt();
    if (!unlocked) return false;

    final sessions = await _bootstrapper.loadUnlockedSessions(storageService);
    _sessionRepository.seed(sessions);
    _needsUnlock = false;
    notifyListeners();
    return true;
  }

  // --- In-Progress Session ---

  // Serializes every marker save and clear made through AppState, whoever
  // the caller is (HomeScreen's checkpoints, NotesScreen's clear after it
  // stores a session; issue #218), so a fire-and-forget clear can never run
  // alongside a save's multi-step atomic write on the same file.
  Future<void> _markerOps = Future.value();

  Future<T> _serializeMarkerOp<T>(Future<T> Function() op) {
    final result = _markerOps.then((_) => op());
    _markerOps = result.then((_) {}, onError: (Object _) {});
    return result;
  }

  Future<void> saveInProgressSession({
    required String id,
    required DateTime startDate,
    required int elapsedSeconds,
    required TimerMode timerMode,
    required int targetDuration,
  }) =>
      _serializeMarkerOp(() => storageService.saveInProgressSession(
            id: id,
            startDate: startDate,
            elapsedSeconds: elapsedSeconds,
            timerMode: timerMode.toStorageString(),
            targetDuration: targetDuration,
          ));

  /// For a session that ended but could not be stored (issue #218): writes
  /// its marker with the final duration, how it finished and when, so
  /// recovery rebuilds it as it ended rather than from the last checkpoint.
  /// Also writes it if no marker is on disk (e.g. the start marker's save
  /// failed), since it is then the only copy. Leaves a marker that belongs
  /// to another session alone.
  Future<void> markInProgressSessionFinished(
    SessionModel session, {
    required DateTime startDate,
    required int targetDuration,
  }) =>
      _serializeMarkerOp(() async {
        final data = await storageService.loadInProgressSession();
        if (data != null && data['id'] != session.id) return;
        await storageService.saveInProgressSession(
          id: session.id,
          startDate: startDate,
          elapsedSeconds: session.duration,
          timerMode: session.timerMode.toStorageString(),
          targetDuration: targetDuration,
          completedFully: session.completedFully,
          endDate: session.date,
        );
      });

  /// Stores a session left in the marker by a store that failed when it
  /// ended (see [markInProgressSessionFinished]), then clears the marker.
  /// A no-op when the marker is absent or belongs to a session still
  /// running. If the store fails again the marker is kept.
  Future<void> storeFinishedInProgressSession() =>
      _serializeMarkerOp(() async {
        final data = await storageService.loadInProgressSession();
        if (data == null || !data.containsKey('completedFully')) return;
        final session = sessionFromMarker(data);
        if (session != null) {
          await _sessionRepository.addIfAbsent(session);
          notifyListeners();
        }
        await storageService.clearInProgressSession();
      });

  Future<void> clearInProgressSession() =>
      _serializeMarkerOp(storageService.clearInProgressSession);

  /// Clears the in-progress marker only if it belongs to [sessionId], so a
  /// late clear for a finished session can never delete the marker of a
  /// session started after it.
  Future<void> clearInProgressSessionFor(String sessionId) =>
      _serializeMarkerOp(() async {
        final data = await storageService.loadInProgressSession();
        if (data != null && data['id'] == sessionId) {
          await storageService.clearInProgressSession();
        }
      });

  // --- Config ---

  Future<void> updateConfig(ConfigModel config) async {
    try {
      await _configController.updateConfig(config);
    } finally {
      // ConfigController adopts [config] in memory before saving, so apply
      // it even when the save throws, keeping the quote filter (and the
      // screen) consistent with [config] as callers will read it.
      _onConfigChanged();
    }
  }

  Future<void> mutateConfig(
    ConfigModel Function(ConfigModel current) transform,
  ) async {
    if (await _configController.mutateConfig(transform)) _onConfigChanged();
  }

  /// Like [mutateConfig], for a change to a bell or the background music:
  /// afterwards, deletes the stored audio files no setting uses any more.
  Future<void> mutateAudioConfig(
    ConfigModel Function(ConfigModel current) transform,
  ) async {
    await mutateConfig(transform);
    await _pruneCustomAudio();
  }

  Future<void> _pruneCustomAudio() async {
    try {
      await customAudioStore.prune(config);
    } catch (e) {
      debugPrint('AppState: pruning custom audio failed: $e');
    }
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (await _configController.setLanguage(language)) _onConfigChanged();
  }

  // Every config write goes through here. ConfigController.mutateConfig
  // reloads the config from disk, so even a change to an unrelated field
  // can change quoteSources; keep QuoteService's filter in step (issue
  // #139). Startup and import set the filter themselves.
  void _onConfigChanged() {
    quoteService.setEnabledSources(config.quoteSources);
    notifyListeners();
  }

  // --- Quotes ---

  /// Adds a user quote and notifies listeners, since adding one can change
  /// [QuoteService.todayQuote] (e.g. the first quote when none existed).
  Future<void> addUserQuote(QuoteModel quote) async {
    await quoteService.addUserQuote(quote);
    notifyListeners();
  }

  /// Moves [QuoteService.todayQuote] to the current day's quote if the day
  /// changed since it was picked (e.g. on resume after midnight, issue
  /// #224), notifying listeners only when the quote changed.
  void refreshDailyQuote() {
    if (quoteService.updateForToday()) notifyListeners();
  }

  // --- Sessions ---

  Future<void> addSession(SessionModel session) async {
    await _sessionRepository.add(session);
    notifyListeners();
  }

  /// Stores [session] unless one with its id is already stored; see
  /// [SessionRepository.addIfAbsent].
  Future<void> addSessionIfAbsent(SessionModel session) async {
    await _sessionRepository.addIfAbsent(session);
    notifyListeners();
  }

  /// Replaces the stored session with [session]'s id, or adds it; see
  /// [SessionRepository.upsert].
  Future<void> upsertSession(SessionModel session) async {
    await _sessionRepository.upsert(session);
    notifyListeners();
  }

  List<SessionModel> filterByTag(String tag) =>
      _sessionRepository.filterByTag(tag);

  Future<void> deleteSessions(Iterable<String> sessionIds) async {
    await _sessionRepository.delete(sessionIds);
    notifyListeners();
  }

  List<SessionModel> filterByTags(Iterable<String> tags) =>
      _sessionRepository.filterByTags(tags);

  // --- Tags ---

  Future<void> addTag(String tag) async {
    if (await _configController.addTag(tag)) _onConfigChanged();
  }

  Future<void> removeTag(String tag) async {
    if (await _configController.removeTag(tag)) _onConfigChanged();
  }

  // --- Import ---

  Future<bool> importData(String content, {bool replaceAll = true}) async {
    final success =
        await _importCoordinator.importData(content, replaceAll: replaceAll);
    // An imported config never uses this device's audio files.
    await _pruneCustomAudio();
    notifyListeners();
    return success;
  }
}
