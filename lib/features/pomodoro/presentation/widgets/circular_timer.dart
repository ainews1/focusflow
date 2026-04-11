import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:focusflow/core/extensions/date_extensions.dart';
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
        TimerType.shortBreak => const Color(0xFF4CAF50),
        TimerType.longBreak => const Color(0xFF2196F3),
      };

  String _labelForType() => switch (type) {
        TimerType.work => 'Focus',
        TimerType.shortBreak => 'Short Break',
        TimerType.longBreak => 'Long Break',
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
                style: theme.textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w300,
                  color: theme.colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _labelForType(),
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
