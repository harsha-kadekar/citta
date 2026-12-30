import '../models/session_model.dart';

class StatsResult {
  final int totalSessions;
  final int currentStreak;
  final int longestStreak;
  final int averageDurationSeconds;
  final int totalDurationSeconds;

  const StatsResult({
    required this.totalSessions,
    required this.currentStreak,
    required this.longestStreak,
    required this.averageDurationSeconds,
    required this.totalDurationSeconds,
  });
}

class StatsService {
  const StatsService();

  StatsResult calculateStats(List<SessionModel> sessions, {DateTime? now}) {
    if (sessions.isEmpty) {
      return const StatsResult(
        totalSessions: 0,
        currentStreak: 0,
        longestStreak: 0,
        averageDurationSeconds: 0,
        totalDurationSeconds: 0,
      );
    }

    final totalSessions = sessions.length;
    final totalDuration =
        sessions.fold<int>(0, (sum, s) => sum + s.duration);
    final avgDuration = totalDuration ~/ totalSessions;

    // Streaks count calendar days. Each session's local date is kept as a UTC
    // midnight, so consecutive days are always exactly 24 hours apart, even
    // across a daylight saving change (issue #219).
    final uniqueDays = <DateTime>{
      for (final session in sessions) _calendarDay(session.date.toLocal()),
    };

    final sortedDays = uniqueDays.toList()..sort();
    int currentStreak = 0;
    int longestStreak = 0;
    int streak = 1;

    for (int i = 1; i < sortedDays.length; i++) {
      final diff = sortedDays[i].difference(sortedDays[i - 1]).inDays;
      if (diff == 1) {
        streak++;
      } else {
        if (streak > longestStreak) longestStreak = streak;
        streak = 1;
      }
    }
    if (streak > longestStreak) longestStreak = streak;

    // Current streak: count back from today, or from yesterday if there is no
    // session yet today.
    final todayDate = _calendarDay((now ?? DateTime.now()).toLocal());
    final yesterdayDate = _previousDay(todayDate);
    if (uniqueDays.contains(todayDate) || uniqueDays.contains(yesterdayDate)) {
      var checkDate =
          uniqueDays.contains(todayDate) ? todayDate : yesterdayDate;
      while (uniqueDays.contains(checkDate)) {
        currentStreak++;
        checkDate = _previousDay(checkDate);
      }
    }

    return StatsResult(
      totalSessions: totalSessions,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      averageDurationSeconds: avgDuration,
      totalDurationSeconds: totalDuration,
    );
  }

  /// The calendar day of [local] (read in its own time zone) as a UTC
  /// midnight, which has no daylight saving changes.
  static DateTime _calendarDay(DateTime local) =>
      DateTime.utc(local.year, local.month, local.day);

  static DateTime _previousDay(DateTime utcDay) =>
      DateTime.utc(utcDay.year, utcDay.month, utcDay.day - 1);

  /// Get sessions grouped by date for calendar display.
  Map<DateTime, List<SessionModel>> groupByDate(
      List<SessionModel> sessions) {
    final map = <DateTime, List<SessionModel>>{};
    for (final session in sessions) {
      final date = session.date.toLocal();
      final key = DateTime(date.year, date.month, date.day);
      map.putIfAbsent(key, () => []).add(session);
    }
    return map;
  }
}
