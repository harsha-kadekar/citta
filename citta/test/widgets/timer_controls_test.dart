import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:citta/services/timer_service.dart';
import 'package:citta/theme/app_theme.dart';
import 'package:citta/widgets/timer_controls.dart';

/// No-op ticker so [TimerService.start]/[pause] don't schedule a real
/// [Timer.periodic] that would otherwise leak past the test.
class _FakeTicker implements TimerTickerBase {
  @override
  void start(Duration interval, void Function() onTick) {}

  @override
  void cancel() {}
}

Widget _app(ThemeData theme, Widget child) => MaterialApp(
      theme: theme,
      home: Scaffold(body: child),
    );

void main() {
  group('TimerControls — running state', () {
    testWidgets(
        'pause/stop icons use colorScheme.secondary/error under the light theme',
        (tester) async {
      final timerService = TimerService(ticker: _FakeTicker())..start();

      await tester.pumpWidget(_app(
        AppTheme.lightTheme(),
        TimerControls(
          timerService: timerService,
          onPause: () {},
          onResume: () {},
          onStop: () {},
        ),
      ));

      final pauseIcon = tester.widget<Icon>(find.byIcon(Icons.pause_rounded));
      final stopIcon = tester.widget<Icon>(find.byIcon(Icons.stop_rounded));
      expect(pauseIcon.color, AppColors.secondary);
      expect(stopIcon.color, AppColors.error);
    });

    testWidgets(
        'pause/stop icons adapt to colorScheme.secondary/error under the dark theme',
        (tester) async {
      final timerService = TimerService(ticker: _FakeTicker())..start();

      await tester.pumpWidget(_app(
        AppTheme.darkTheme(),
        TimerControls(
          timerService: timerService,
          onPause: () {},
          onResume: () {},
          onStop: () {},
        ),
      ));

      final pauseIcon = tester.widget<Icon>(find.byIcon(Icons.pause_rounded));
      final stopIcon = tester.widget<Icon>(find.byIcon(Icons.stop_rounded));
      expect(pauseIcon.color, DarkAppColors.secondary,
          reason: 'pause icon must not hardcode the light-theme AppColors.secondary');
      expect(pauseIcon.color, isNot(AppColors.secondary));
      expect(stopIcon.color, DarkAppColors.error,
          reason: 'stop icon must not hardcode the light-theme AppColors.error');
      expect(stopIcon.color, isNot(AppColors.error));
    });
  });

  group('TimerControls — paused state', () {
    testWidgets(
        'resume/stop icons use colorScheme.primary/error under the light theme',
        (tester) async {
      final timerService = TimerService(ticker: _FakeTicker())
        ..start()
        ..pause();

      await tester.pumpWidget(_app(
        AppTheme.lightTheme(),
        TimerControls(
          timerService: timerService,
          onPause: () {},
          onResume: () {},
          onStop: () {},
        ),
      ));

      final resumeIcon =
          tester.widget<Icon>(find.byIcon(Icons.play_arrow_rounded));
      final stopIcon = tester.widget<Icon>(find.byIcon(Icons.stop_rounded));
      expect(resumeIcon.color, AppColors.primary);
      expect(stopIcon.color, AppColors.error);
    });

    testWidgets(
        'resume/stop icons adapt to colorScheme.primary/error under the dark theme',
        (tester) async {
      final timerService = TimerService(ticker: _FakeTicker())
        ..start()
        ..pause();

      await tester.pumpWidget(_app(
        AppTheme.darkTheme(),
        TimerControls(
          timerService: timerService,
          onPause: () {},
          onResume: () {},
          onStop: () {},
        ),
      ));

      final resumeIcon =
          tester.widget<Icon>(find.byIcon(Icons.play_arrow_rounded));
      final stopIcon = tester.widget<Icon>(find.byIcon(Icons.stop_rounded));
      expect(resumeIcon.color, DarkAppColors.primary,
          reason: 'resume icon must not hardcode the light-theme AppColors.primary');
      expect(resumeIcon.color, isNot(AppColors.primary));
      expect(stopIcon.color, DarkAppColors.error);
      expect(stopIcon.color, isNot(AppColors.error));
    });
  });

  group('TimerControls — direction', () {
    Rect circle(WidgetTester tester, IconData icon) => tester.getRect(find
        .ancestor(of: find.byIcon(icon), matching: find.byType(Container))
        .first);

    Future<void> pump(WidgetTester tester, TimerService timerService,
        {Axis? direction}) {
      return tester.pumpWidget(_app(
        AppTheme.lightTheme(),
        Center(
          child: direction == null
              ? TimerControls(
                  timerService: timerService,
                  onPause: () {},
                  onResume: () {},
                  onStop: () {},
                )
              : TimerControls(
                  timerService: timerService,
                  onPause: () {},
                  onResume: () {},
                  onStop: () {},
                  direction: direction,
                ),
        ),
      ));
    }

    testWidgets('lays the buttons out in a row by default', (tester) async {
      final timerService = TimerService(ticker: _FakeTicker())..start();
      await pump(tester, timerService);
      final pause = circle(tester, Icons.pause_rounded);
      final stop = circle(tester, Icons.stop_rounded);
      expect(pause.center.dy, stop.center.dy);
      expect(stop.left - pause.right, 32);
    });

    testWidgets('stacks the buttons when vertical, while running',
        (tester) async {
      final timerService = TimerService(ticker: _FakeTicker())..start();
      await pump(tester, timerService, direction: Axis.vertical);
      final pause = circle(tester, Icons.pause_rounded);
      final stop = circle(tester, Icons.stop_rounded);
      expect(pause.center.dx, stop.center.dx);
      expect(stop.top - pause.bottom, 32);
    });

    testWidgets('stacks the buttons when vertical, while paused',
        (tester) async {
      final timerService = TimerService(ticker: _FakeTicker())
        ..start()
        ..pause();
      await pump(tester, timerService, direction: Axis.vertical);
      final resume = circle(tester, Icons.play_arrow_rounded);
      final stop = circle(tester, Icons.stop_rounded);
      expect(resume.center.dx, stop.center.dx);
      expect(stop.top - resume.bottom, 32);
    });
  });
}
