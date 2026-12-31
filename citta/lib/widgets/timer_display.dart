import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';
import 'package:citta/l10n/app_localizations.dart';
import '../services/timer_service.dart';
import '../theme/adaptive_colors.dart';
import '../theme/theme_ornament.dart';
import 'ornament_painters.dart';
import 'ornaments.dart';

class TimerDisplay extends StatelessWidget {
  final TimerService timerService;

  const TimerDisplay({super.key, required this.timerService});

  /// The width and height of the timer.
  static const extent = 240.0;

  /// In a decorated theme the ring is a little smaller, which leaves more
  /// room for the decoration around it.
  static const _ornamentedRadius = 112.0;

  /// Whether the clock, at the user's text size, fits inside the smaller ring.
  /// If not, the timer keeps its full size and gets no decoration.
  static bool _fitsOrnamentedRing(
      BuildContext context, TimerService timerService) {
    final time = timerService.displayTime;
    final colons = ':'.allMatches(time).length;
    final digits = time.length - colons;
    final fontSize = MediaQuery.textScalerOf(context).scale(48);
    // Digit and colon widths of common system fonts, plus letter spacing.
    final width =
        fontSize * (0.56 * digits + 0.25 * colons) + 2 * time.length;
    final clockRadius = Offset(width / 2, fontSize / 2).distance;
    return clockRadius <= _ornamentedRadius - 4;
  }

  /// The decoration to draw around this timer, or null when the clock leaves
  /// no room for it.
  static OrnamentRingTarget? ornamentRing(
      BuildContext context, TimerService timerService, OrnamentStyle style) {
    if (!_fitsOrnamentedRing(context, timerService)) return null;
    return OrnamentRingTarget(
      extent: extent,
      // The edge of the ring itself: 8px dots, or a 5px line.
      radius: _ornamentedRadius + (style == OrnamentStyle.rangoli ? 4 : 2.5),
      // Short of the pause and stop buttons, 40px below.
      maxOverhang: style == OrnamentStyle.ilkal ? 29 : 34,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCountdown = timerService.mode == TimerMode.countdown;
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final ornament = context.ornament;
    final ringColor = timerService.state == TimerState.paused
        ? colorScheme.secondary
        : colorScheme.primary;
    final ringExtent =
        ornament != null && _fitsOrnamentedRing(context, timerService)
            ? _ornamentedRadius * 2
            : extent;
    final ringWidth = ornament == null ? 4.0 : 5.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Circular progress (for countdown only)
        SizedBox(
          width: extent,
          height: extent,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (ornament?.style == OrnamentStyle.rangoli)
                _DotTimer(
                  extent: ringExtent,
                  progress: isCountdown ? timerService.progress : null,
                  color: ringColor,
                )
              else if (isCountdown)
                SizedBox(
                  width: ringExtent,
                  height: ringExtent,
                  child: CircularProgressIndicator(
                    value: timerService.progress,
                    strokeWidth: ringWidth,
                    strokeCap: ornament == null ? null : StrokeCap.round,
                    backgroundColor: Theme.of(context).dividerColor,
                    valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                  ),
                )
              else
                Container(
                  width: ringExtent,
                  height: ringExtent,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: ringColor.withValues(alpha: 0.3),
                      width: ringWidth,
                    ),
                  ),
                ),
              // Time text
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timerService.displayTime,
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w300,
                      color: colorScheme.onSurface,
                      letterSpacing: 2,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (timerService.state == TimerState.paused)
                    Text(
                      l10n.timerPaused,
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.secondary,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Rangoli's ring of dots. A [progress] is announced to screen readers the
/// way [CircularProgressIndicator] announces it.
class _DotTimer extends StatelessWidget {
  final double extent;
  final double? progress;
  final Color color;

  const _DotTimer({
    required this.extent,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final value = progress;
    final dots = SizedBox.square(
      dimension: extent,
      child: CustomPaint(
        key: const ValueKey('ornament-dot-timer'),
        painter: DotTimerPainter(
          progress: value,
          color: value == null ? color.withValues(alpha: 0.5) : color,
          trackColor: context.adaptiveColors.textSecondary,
        ),
      ),
    );
    if (value == null) return dots;
    return Semantics(
      role: SemanticsRole.progressBar,
      minValue: '0',
      maxValue: '100',
      value: '${(value.clamp(0.0, 1.0) * 100).round()}',
      child: dots,
    );
  }
}
