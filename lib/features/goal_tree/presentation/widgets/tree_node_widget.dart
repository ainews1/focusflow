import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:focusflow/features/goal_tree/domain/entities/goal_tree_node.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';

class TreeNodeWidget extends StatelessWidget {
  const TreeNodeWidget({
    required this.node,
    this.isRoot = false,
    this.onNodeTap,
    super.key,
  });

  final GoalTreeNode node;
  final bool isRoot;
  final void Function(TaskEntity task)? onNodeTap;

  static const _doneGlow = Color(0xFF00E676);
  static const _activeGlow = Color(0xFFFFAB40);
  static const _todoColor = Color(0xFF455A64);

  Color get _nodeColor => switch (node.task.status) {
        TaskStatus.done => _doneGlow,
        TaskStatus.inProgress => _activeGlow,
        TaskStatus.todo => _todoColor,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDone = node.task.status == TaskStatus.done;
    final isActive = node.task.status == TaskStatus.inProgress;
    final hasChildren = node.children.isNotEmpty;
    final progress = node.progress;
    final color = _nodeColor;
    final nodeSize = isRoot ? 160.0 : 120.0;

    Widget nodeWidget = GestureDetector(
      onTap: () => onNodeTap?.call(node.task),
      child: SizedBox(
        width: nodeSize,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The glowing orb
            Container(
              width: isRoot ? 64 : 44,
              height: isRoot ? 64 : 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: isDone ? 0.25 : 0.1),
                border: Border.all(
                  color: color.withValues(alpha: isDone ? 0.9 : 0.5),
                  width: isRoot ? 2.5 : 2,
                ),
                boxShadow: [
                  if (isDone || isActive)
                    BoxShadow(
                      color: color.withValues(alpha: isDone ? 0.5 : 0.3),
                      blurRadius: isDone ? 20 : 12,
                      spreadRadius: isDone ? 4 : 2,
                    ),
                ],
              ),
              child: Center(
                child: hasChildren
                    ? _ProgressOrb(
                        progress: progress,
                        color: color,
                        size: isRoot ? 36 : 26,
                        isDone: isDone,
                      )
                    : Icon(
                        isDone
                            ? Icons.check_rounded
                            : isActive
                                ? Icons.play_arrow_rounded
                                : Icons.circle_outlined,
                        size: isRoot ? 28 : 20,
                        color: color.withValues(alpha: isDone ? 1.0 : 0.7),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            // Label
            Text(
              node.task.title,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isDone
                    ? _doneGlow.withValues(alpha: 0.9)
                    : isActive
                        ? Colors.white.withValues(alpha: 0.95)
                        : Colors.white.withValues(alpha: 0.5),
                fontWeight: isRoot ? FontWeight.w700 : FontWeight.w500,
                fontSize: isRoot ? 13 : 11,
                letterSpacing: isRoot ? 0.3 : 0,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (hasChildren) ...[
              const SizedBox(height: 3),
              Text(
                '${node.completedTasks}/${node.totalTasks}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color.withValues(alpha: 0.7),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    // Pulsing animation for in-progress nodes
    if (isActive) {
      nodeWidget = nodeWidget
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(end: 1.04, duration: 1800.ms, curve: Curves.easeInOut);
    }

    // Pop-in animation for completed nodes
    if (isDone) {
      nodeWidget = nodeWidget
          .animate()
          .scaleXY(begin: 0.9, end: 1.0, duration: 400.ms, curve: Curves.elasticOut);
    }

    return nodeWidget;
  }
}

/// A tiny circular progress indicator drawn with custom paint inside the orb.
class _ProgressOrb extends StatelessWidget {
  const _ProgressOrb({
    required this.progress,
    required this.color,
    required this.size,
    required this.isDone,
  });

  final double progress;
  final Color color;
  final double size;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ProgressArcPainter(
        progress: progress,
        color: color,
        isDone: isDone,
      ),
      child: Center(
        child: progress > 0
            ? Text(
                '${(progress * 100).round()}',
                style: TextStyle(
                  color: color.withValues(alpha: isDone ? 1.0 : 0.8),
                  fontSize: size * 0.35,
                  fontWeight: FontWeight.w800,
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}

class _ProgressArcPainter extends CustomPainter {
  _ProgressArcPainter({
    required this.progress,
    required this.color,
    required this.isDone,
  });

  final double progress;
  final Color color;
  final bool isDone;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;

    // Background track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = color.withValues(alpha: isDone ? 1.0 : 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ProgressArcPainter old) =>
      progress != old.progress || color != old.color;
}
