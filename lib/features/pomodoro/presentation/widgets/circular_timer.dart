import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:focusflow/app/theme/app_theme.dart';
import 'package:focusflow/core/extensions/date_extensions.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';

class CircularTimer extends StatelessWidget {
  const CircularTimer({
    required this.remaining,
    required this.total,
    required this.type,
    this.size = 260,
    super.key,
  });

  final Duration remaining;
  final Duration total;
  final TimerType type;
  final double size;

  Color _colorForType(ColorScheme scheme) => switch (type) {
        TimerType.work => scheme.primary,
        TimerType.shortBreak => AppColors.success,
        TimerType.longBreak => AppColors.priorityMedium,
      };

  String _labelForType(AppLocalizations l10n) => switch (type) {
        TimerType.work => l10n.navFocus,
        TimerType.shortBreak => l10n.pomodoroShortBreak,
        TimerType.longBreak => l10n.pomodoroLongBreak,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _colorForType(theme.colorScheme);
    final progress =
        total.inSeconds > 0 ? remaining.inSeconds / total.inSeconds : 0.0;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _TimerPainter(
          progress: progress,
          color: color,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          strokeWidth: 10,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                remaining.formatted,
                style: theme.textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: -2,
                  color: theme.colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _labelForType(context.l10n),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerPainter extends CustomPainter {
  _TimerPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color backgroundColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;

    // Background circle.
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    // Soft glow under the progress arc.
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = color.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // Progress arc.
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // Start at top.
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_TimerPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
