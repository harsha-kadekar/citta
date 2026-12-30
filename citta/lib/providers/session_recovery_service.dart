import '../models/session_model.dart';
import '../models/timer_mode.dart';
import '../services/storage_service.dart';

/// Recovers a session left in progress by a previous run that was
/// interrupted (killed, crashed) before it could be saved normally.
class SessionRecoveryService {
  const SessionRecoveryService();

  /// If a saved in-progress marker exists, appends the recovered session to
  /// [existingSessions] and persists the merged list under storage's write
  /// lock, then clears the marker. Returns [existingSessions] unchanged
  /// (same reference) if there is nothing to recover.
  ///
  /// Never throws: a failure anywhere after the recovered session is built
  /// (parsing the marker, persisting it, or clearing it) is swallowed here,
  /// with a best-effort attempt to still clear the marker, and the
  /// already-built (but possibly unpersisted) session list is returned
  /// regardless — so a save failure loses at most the persistence of that
  /// one recovery, not the recovered session itself for the rest of this
  /// run.
  Future<List<SessionModel>> recover(
    StorageService storageService,
    List<SessionModel> existingSessions,
  ) async {
    final data = await storageService.loadInProgressSession();
    if (data == null) return existingSessions;

    var sessions = existingSessions;
    try {
      final session = sessionFromMarker(data);
      if (session != null &&
          !existingSessions.any((s) => s.id == session.id)) {
        sessions = List.unmodifiable([...existingSessions, session]);
        await storageService.runExclusive(
          () => storageService.saveSessions(sessions),
        );
      }
      await storageService.clearInProgressSession();
    } catch (_) {
      await storageService.clearInProgressSession().catchError((_) {});
    }

    return sessions;
  }
}

/// Builds the session an in-progress marker describes, or null if it never
/// got past zero seconds. A marker for a session that ended but could not be
/// stored (it has `completedFully`, issue #218) keeps how it finished and its
/// end time; an interrupted one is incomplete and dated at its start.
/// Throws if the marker is malformed.
SessionModel? sessionFromMarker(Map<String, dynamic> data) {
  final elapsed = data['elapsedSeconds'] as int? ?? 0;
  if (elapsed <= 0) return null;
  final endDate = data['endDate'] as String?;
  return SessionModel(
    id: data['id'] as String,
    date: DateTime.parse(endDate ?? data['startDate'] as String),
    duration: elapsed,
    timerMode: TimerModeStorage.fromStorageString(data['timerMode'] as String?),
    completedFully: data['completedFully'] as bool? ?? false,
  );
}
