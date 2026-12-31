import 'package:flutter/material.dart';
import '../services/timer_service.dart';

class TimerControls extends StatelessWidget {
  /// The diameter of each button.
  static const buttonSize = 56.0;

  final TimerService timerService;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onStop;

  /// Whether the buttons sit side by side (the default) or one above the
  /// other.
  final Axis direction;

  const TimerControls({
    super.key,
    required this.timerService,
    required this.onPause,
    required this.onResume,
    required this.onStop,
    this.direction = Axis.horizontal,
  });

  @override
  Widget build(BuildContext context) {
    final state = timerService.state;
    final colorScheme = Theme.of(context).colorScheme;

    final gap = direction == Axis.horizontal
        ? const SizedBox(width: 32)
        : const SizedBox(height: 32);

    return Flex(
      direction: direction,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize:
          direction == Axis.horizontal ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (state == TimerState.running) ...[
          // Pause button
          _CircleButton(
            icon: Icons.pause_rounded,
            color: colorScheme.secondary,
            onTap: onPause,
            size: buttonSize,
          ),
          gap,
          // Stop button
          _CircleButton(
            icon: Icons.stop_rounded,
            color: colorScheme.error,
            onTap: onStop,
            size: buttonSize,
          ),
        ] else if (state == TimerState.paused) ...[
          // Resume button
          _CircleButton(
            icon: Icons.play_arrow_rounded,
            color: colorScheme.primary,
            onTap: onResume,
            size: buttonSize,
          ),
          gap,
          // Stop button
          _CircleButton(
            icon: Icons.stop_rounded,
            color: colorScheme.error,
            onTap: onStop,
            size: buttonSize,
          ),
        ],
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final double size;

  const _CircleButton({
    required this.icon,
    required this.color,
    required this.onTap,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha:0.1),
          border: Border.all(color: color.withValues(alpha:0.3), width: 2),
        ),
        child: Icon(icon, color: color, size: size * 0.5),
      ),
    );
  }
}
