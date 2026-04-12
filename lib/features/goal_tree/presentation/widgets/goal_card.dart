import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:focusflow/features/goal_tree/domain/entities/goal_tree_node.dart';

class GoalCard extends StatelessWidget {
  const GoalCard({
    required this.goal,
    required this.onTap,
    this.onLongPress,
    this.index = 0,
    super.key,
  });

  final GoalTreeNode goal;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final int index;

  static const _doneGlow = Color(0xFF00E676);
  static const _activeGlow = Color(0xFFFFAB40);
  static const _todoGlow = Color(0xFF546E7A);

  Color get _accentColor {
    final p = goal.progress;
    if (p >= 1.0) return _doneGlow;
    if (p > 0) return _activeGlow;
    return _todoGlow;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = goal.progress;
    final completed = goal.completedTasks;
    final total = goal.totalTasks;
    final accent = _accentColor;
    final isDone = progress >= 1.0;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF1A1A2E),
              const Color(0xFF16213E),
              accent.withValues(alpha: 0.08),
            ],
          ),
          border: Border.all(
            color: accent.withValues(alpha: 0.25),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: isDone ? 0.2 : 0.08),
              blurRadius: isDone ? 24 : 12,
              spreadRadius: isDone ? 2 : 0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              // Progress orb
              _ProgressOrb(
                progress: progress,
                accent: accent,
                isDone: isDone,
              ),
              const SizedBox(width: 20),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.task.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SizedBox(
                        height: 6,
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor:
                              Colors.white.withValues(alpha: 0.06),
                          color: accent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          isDone
                              ? Icons.check_circle_rounded
                              : Icons.account_tree_rounded,
                          size: 14,
                          color: accent.withValues(alpha: 0.8),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$completed of $total tasks',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            progress > 0
                                ? '${(progress * 100).round()}%'
                                : '',
                            style: TextStyle(
                              color: accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (goal.task.tags.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: goal.task.tags.map((tag) {
                          final tagColor = Color(tag.color);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: tagColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: tagColor.withValues(alpha: 0.25),
                                width: 0.5,
                              ),
                            ),
                            child: Text(
                              tag.name,
                              style: TextStyle(
                                color: tagColor.withValues(alpha: 0.9),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              // Arrow
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.white.withValues(alpha: 0.2),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(
          duration: 400.ms,
          delay: Duration(milliseconds: index * 80),
        )
        .slideY(
          begin: 0.08,
          end: 0,
          duration: 400.ms,
          delay: Duration(milliseconds: index * 80),
          curve: Curves.easeOut,
        );
  }
}

class _ProgressOrb extends StatelessWidget {
  const _ProgressOrb({
    required this.progress,
    required this.accent,
    required this.isDone,
  });

  final double progress;
  final Color accent;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: accent.withValues(alpha: 0.08),
        border: Border.all(
          color: accent.withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          if (isDone)
            BoxShadow(
              color: accent.withValues(alpha: 0.35),
              blurRadius: 16,
              spreadRadius: 2,
            ),
        ],
      ),
      child: CustomPaint(
        painter: _ArcPainter(progress: progress, color: accent),
        child: Center(
          child: isDone
              ? Icon(Icons.star_rounded, color: accent, size: 24)
              : progress > 0
                  ? Text(
                      '${(progress * 100).round()}',
                      style: TextStyle(
                        color: accent,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    )
                  : const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 1;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = color.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      progress != old.progress || color != old.color;
}
