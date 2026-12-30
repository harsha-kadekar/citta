import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:citta/models/session_model.dart';
import 'package:citta/models/timer_mode.dart';
import 'package:citta/services/stats_service.dart';

void main() {
  late StatsService statsService;

  setUp(() {
    statsService = const StatsService();
  });

  // Dates [daysAgo] calendar days before [now], at noon. Stepping by calendar
  // day rather than subtracting 24 hours keeps these tests right in a time zone
  // with DST: CI also runs this file under TZ=America/Chicago (issue #219).
  DateTime daysBefore(DateTime now, int daysAgo, {int hour = 12}) =>
      DateTime(now.year, now.month, now.day - daysAgo, hour);

  group('StatsService', () {
    test('empty sessions returns zeros', () {
      final stats = statsService.calculateStats([]);
      expect(stats.totalSessions, 0);
      expect(stats.currentStreak, 0);
      expect(stats.longestStreak, 0);
      expect(stats.averageDurationSeconds, 0);
    });

    test('single session stats', () {
      final sessions = [
        SessionModel(
          id: '1',
          date: DateTime.now(),
          duration: 600,
          timerMode: TimerMode.countdown,
        ),
      ];
      final stats = statsService.calculateStats(sessions);
      expect(stats.totalSessions, 1);
      expect(stats.currentStreak, 1);
      expect(stats.longestStreak, 1);
      expect(stats.averageDurationSeconds, 600);
    });

    test('consecutive days streak', () {
      final now = DateTime.now();
      final sessions = [
        SessionModel(
          id: '1',
          date: daysBefore(now, 0),
          duration: 600,
          timerMode: TimerMode.countdown,
        ),
        SessionModel(
          id: '2',
          date: daysBefore(now, 1),
          duration: 600,
          timerMode: TimerMode.countdown,
        ),
        SessionModel(
          id: '3',
          date: daysBefore(now, 2),
          duration: 600,
          timerMode: TimerMode.countdown,
        ),
      ];
      final stats = statsService.calculateStats(sessions, now: now);
      expect(stats.currentStreak, 3);
      expect(stats.longestStreak, 3);
    });

    test('broken streak', () {
      final now = DateTime.now();
      final sessions = [
        SessionModel(
          id: '1',
          date: daysBefore(now, 0),
          duration: 600,
          timerMode: TimerMode.countdown,
        ),
        // Gap of 1 day
        SessionModel(
          id: '2',
          date: daysBefore(now, 3),
          duration: 600,
          timerMode: TimerMode.countdown,
        ),
        SessionModel(
          id: '3',
          date: daysBefore(now, 4),
          duration: 600,
          timerMode: TimerMode.countdown,
        ),
      ];
      final stats = statsService.calculateStats(sessions, now: now);
      expect(stats.currentStreak, 1);
      expect(stats.longestStreak, 2);
    });

    test('average duration calculation', () {
      final now = DateTime.now();
      final sessions = [
        SessionModel(
          id: '1',
          date: daysBefore(now, 0),
          duration: 600,
          timerMode: TimerMode.countdown,
        ),
        SessionModel(
          id: '2',
          date: daysBefore(now, 1),
          duration: 1200,
          timerMode: TimerMode.countdown,
        ),
      ];
      final stats = statsService.calculateStats(sessions);
      expect(stats.averageDurationSeconds, 900);
      expect(stats.totalDurationSeconds, 1800);
    });

    test('multiple sessions on same day count as one day for streak', () {
      // Pin to noon so subtracting 2 hours never crosses midnight.
      final now = DateTime.now();
      final todayNoon = DateTime(now.year, now.month, now.day, 12);
      final sessions = [
        SessionModel(
          id: '1',
          date: todayNoon,
          duration: 300,
          timerMode: TimerMode.countdown,
        ),
        SessionModel(
          id: '2',
          date: todayNoon.subtract(const Duration(hours: 2)),
          duration: 300,
          timerMode: TimerMode.countdown,
        ),
      ];
      final stats = statsService.calculateStats(sessions);
      expect(stats.totalSessions, 2);
      expect(stats.currentStreak, 1);
    });
  });

  // Issue #219: streaks across daylight saving time changes. These tests use
  // fixed dates around the 2026 US changes (spring forward 8 March, fall back
  // 1 November) and an injected "now", so they don't depend on the real date.
  // They pass in any time zone; CI also runs this file with
  // TZ=America/Chicago, where the 23- and 25-hour days are real.
  group('streaks across DST', () {
    SessionModel at(DateTime local, [String? id]) => SessionModel(
          id: id ?? local.toIso8601String(),
          date: local,
          duration: 600,
          timerMode: TimerMode.countdown,
        );

    /// One session at [hour] o'clock local time on each of [count] calendar
    /// days, ending on the calendar day [last].
    List<SessionModel> daily(DateTime last, int count, {int hour = 9}) => [
          for (var i = 0; i < count; i++)
            at(DateTime(last.year, last.month, last.day - i, hour)),
        ];

    test('the guard: CI\'s DST run really is in a zone that observes DST', () {
      final springForwardDay =
          DateTime(2026, 3, 9).difference(DateTime(2026, 3, 8));
      final fallBackDay = DateTime(2026, 11, 2).difference(DateTime(2026, 11, 1));
      expect(springForwardDay, const Duration(hours: 23));
      expect(fallBackDay, const Duration(hours: 25));
    }, skip: Platform.environment['CITTA_EXPECT_DST_TZ'] == '1'
        ? false
        : 'only checked when CITTA_EXPECT_DST_TZ=1');

    test('current streak of 66 days up to yesterday, across fall back', () {
      final now = DateTime(2026, 11, 21, 10);
      final sessions = daily(DateTime(2026, 11, 20), 66);
      final stats = statsService.calculateStats(sessions, now: now);
      expect(stats.currentStreak, 66);
      expect(stats.longestStreak, 66);
    });

    test('longest streak of 20 days across spring forward', () {
      final now = DateTime(2026, 6, 1, 10);
      final sessions = daily(DateTime(2026, 3, 15), 20);
      final stats = statsService.calculateStats(sessions, now: now);
      expect(stats.longestStreak, 20);
      expect(stats.currentStreak, 0);
    });

    test('current streak counts back through spring forward', () {
      final now = DateTime(2026, 3, 12, 10);
      final sessions = daily(DateTime(2026, 3, 12), 10);
      final stats = statsService.calculateStats(sessions, now: now);
      expect(stats.currentStreak, 10);
      expect(stats.longestStreak, 10);
    });

    test('longest streak counts through fall back', () {
      final now = DateTime(2026, 12, 20, 10);
      final sessions = daily(DateTime(2026, 11, 5), 10);
      final stats = statsService.calculateStats(sessions, now: now);
      expect(stats.longestStreak, 10);
      expect(stats.currentStreak, 0);
    });

    test('a session on the DST change day counts as yesterday the day after',
        () {
      for (final change in [DateTime(2026, 3, 8), DateTime(2026, 11, 1)]) {
        final now = DateTime(change.year, change.month, change.day + 1, 0, 30);
        final sessions = [at(DateTime(change.year, change.month, change.day, 9))];
        final stats = statsService.calculateStats(sessions, now: now);
        expect(stats.currentStreak, 1, reason: 'day after $change');
      }
    });

    test('late-evening and just-after-midnight sessions are consecutive days',
        () {
      for (final change in [DateTime(2026, 3, 8), DateTime(2026, 11, 1)]) {
        final sessions = [
          at(DateTime(change.year, change.month, change.day - 1, 23, 30)),
          at(DateTime(change.year, change.month, change.day, 0, 30)),
          at(DateTime(change.year, change.month, change.day, 23, 30)),
          at(DateTime(change.year, change.month, change.day + 1, 0, 30)),
        ];
        final now = DateTime(change.year, change.month, change.day + 1, 12);
        final stats = statsService.calculateStats(sessions, now: now);
        expect(stats.currentStreak, 3, reason: 'around $change');
        expect(stats.longestStreak, 3, reason: 'around $change');
      }
    });

    test('injected now decides today and yesterday', () {
      final now = DateTime(2026, 7, 10, 8);
      expect(
        statsService
            .calculateStats([at(DateTime(2026, 7, 9, 20))], now: now)
            .currentStreak,
        1,
      );
      expect(
        statsService
            .calculateStats([at(DateTime(2026, 7, 8, 20))], now: now)
            .currentStreak,
        0,
      );
    });
  });

  group('groupByDate', () {
    test('groups sessions correctly', () {
      final now = DateTime.now();
      final sessions = [
        SessionModel(
          id: '1',
          date: daysBefore(now, 0),
          duration: 600,
          timerMode: TimerMode.countdown,
        ),
        SessionModel(
          id: '2',
          date: daysBefore(now, 0, hour: 10),
          duration: 300,
          timerMode: TimerMode.countdown,
        ),
        SessionModel(
          id: '3',
          date: daysBefore(now, 1),
          duration: 600,
          timerMode: TimerMode.countdown,
        ),
      ];

      final grouped = statsService.groupByDate(sessions);
      expect(grouped.length, 2); // Two unique days
    });
  });
}
