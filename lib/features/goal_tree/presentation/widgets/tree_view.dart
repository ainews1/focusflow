import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/goal_tree/domain/entities/goal_tree_node.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';

// ==========================================================================
// Obsidian-style force-directed graph with expand/collapse
// ==========================================================================

class GoalTreeView extends StatefulWidget {
  const GoalTreeView({
    required this.root,
    this.onNodeTap,
    super.key,
  });

  final GoalTreeNode root;
  final void Function(TaskEntity task)? onNodeTap;

  @override
  State<GoalTreeView> createState() => _GoalTreeViewState();
}

class _GoalTreeViewState extends State<GoalTreeView>
    with SingleTickerProviderStateMixin {
  final List<_GraphNode> _nodes = [];
  final List<_GraphEdge> _edges = [];
  late Ticker _ticker;
  int? _draggedIndex;
  double _elapsed = 0;

  // Collapsed node IDs -- children hidden
  final Set<String> _collapsed = {};

  // Interaction
  Offset _panOffset = Offset.zero;
  bool _panInitialized = false;
  double _scale = 1.0;

  // Physics
  static const double _repulsion = 6000;
  static const double _springK = 0.008;
  static const double _springLength = 140;
  static const double _damping = 0.82;
  static const double _centerGravity = 0.01;

  @override
  void initState() {
    super.initState();
    _buildGraph();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didUpdateWidget(GoalTreeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.root != widget.root) {
      _buildGraph();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  // -- Build graph from tree, respecting collapsed state --------------------

  void _buildGraph() {
    // Preserve positions of existing nodes
    final oldPositions = <String, Offset>{};
    for (final n in _nodes) {
      oldPositions[n.id] = n.position;
    }

    _nodes.clear();
    _edges.clear();
    final rng = math.Random(42);

    void walk(GoalTreeNode treeNode, int? parentIndex, int depth) {
      final idx = _nodes.length;
      final id = treeNode.task.id;

      // Reuse old position or generate new one
      final oldPos = oldPositions[id];
      final angle = rng.nextDouble() * 2 * math.pi;
      final radius = 60.0 + depth * 100.0;

      _nodes.add(_GraphNode(
        id: id,
        treeNode: treeNode,
        position: oldPos ??
            Offset(
              radius * math.cos(angle) + (rng.nextDouble() - 0.5) * 30,
              radius * math.sin(angle) + (rng.nextDouble() - 0.5) * 30,
            ),
        isRoot: parentIndex == null,
        depth: depth,
      ));

      if (parentIndex != null) {
        _edges.add(_GraphEdge(from: parentIndex, to: idx));
      }

      // Only walk children if not collapsed
      if (!_collapsed.contains(id)) {
        for (final child in treeNode.children) {
          walk(child, idx, depth + 1);
        }
      }
    }

    walk(widget.root, null, 0);
  }

  // -- Toggle collapse on tap -----------------------------------------------

  void _toggleCollapse(int index) {
    final id = _nodes[index].id;
    final hasChildren = _nodes[index].treeNode.children.isNotEmpty;
    if (!hasChildren) return;

    setState(() {
      if (_collapsed.contains(id)) {
        _collapsed.remove(id);
      } else {
        _collapsed.add(id);
      }
      _buildGraph();
    });
  }

  // -- Physics tick ---------------------------------------------------------

  void _onTick(Duration elapsed) {
    _elapsed = elapsed.inMilliseconds / 1000.0;
    if (_nodes.length < 2) {
      setState(() {});
      return;
    }

    for (int i = 0; i < _nodes.length; i++) {
      if (i == _draggedIndex) continue;

      var fx = 0.0;
      var fy = 0.0;

      // Repulsion between all visible node pairs
      for (int j = 0; j < _nodes.length; j++) {
        if (i == j) continue;
        final dx = _nodes[i].position.dx - _nodes[j].position.dx;
        final dy = _nodes[i].position.dy - _nodes[j].position.dy;
        final dist = math.sqrt(dx * dx + dy * dy).clamp(25.0, 1500.0);
        final force = _repulsion / (dist * dist);
        fx += (dx / dist) * force;
        fy += (dy / dist) * force;
      }

      // Spring attraction along edges
      for (final edge in _edges) {
        int? other;
        if (edge.from == i) other = edge.to;
        if (edge.to == i) other = edge.from;
        if (other == null) continue;

        final dx = _nodes[other].position.dx - _nodes[i].position.dx;
        final dy = _nodes[other].position.dy - _nodes[i].position.dy;
        final dist = math.sqrt(dx * dx + dy * dy).clamp(1.0, 1500.0);
        final displacement = dist - _springLength;
        fx += (dx / dist) * displacement * _springK;
        fy += (dy / dist) * displacement * _springK;
      }

      // Gravity toward center
      fx += -_nodes[i].position.dx * _centerGravity;
      fy += -_nodes[i].position.dy * _centerGravity;

      _nodes[i].velocity = Offset(
        (_nodes[i].velocity.dx + fx) * _damping,
        (_nodes[i].velocity.dy + fy) * _damping,
      );

      _nodes[i].position += _nodes[i].velocity;
    }

    setState(() {});
  }

  // -- Hit testing ----------------------------------------------------------

  int? _hitTest(Offset localPos) {
    for (int i = _nodes.length - 1; i >= 0; i--) {
      final np = _toScreen(_nodes[i].position);
      final r = _nodeRadius(_nodes[i]);
      if ((localPos - np).distance < r + 12) return i;
    }
    return null;
  }

  Offset _toScreen(Offset world) => world * _scale + _panOffset;
  Offset _toWorld(Offset screen) => (screen - _panOffset) / _scale;

  // -- Node radius based on subtask count -----------------------------------

  double _nodeRadius(_GraphNode node) {
    final totalTasks = node.treeNode.totalTasks;
    // Root: bigger base, scale with children. Leaves: small.
    if (node.isRoot) {
      return (24.0 + totalTasks * 2.0).clamp(28.0, 48.0) * _scale;
    }
    return (12.0 + totalTasks * 2.0).clamp(14.0, 32.0) * _scale;
  }

  // -- Status colors --------------------------------------------------------

  static const _doneColor = Color(0xFF3DD68C);
  static const _activeColor = Color(0xFFFFB454);
  static const _todoColor = Color(0xFF455A64);

  Color _nodeColor(GoalTreeNode n) => switch (n.task.status) {
        TaskStatus.done => _doneColor,
        TaskStatus.inProgress => _activeColor,
        TaskStatus.todo => _todoColor,
      };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (!_panInitialized) {
        _panOffset = Offset(
          constraints.maxWidth / 2,
          constraints.maxHeight / 2,
        );
        _panInitialized = true;
      }

      return GestureDetector(
        onPanStart: (d) {
          _draggedIndex = _hitTest(d.localPosition);
        },
        onPanUpdate: (d) {
          if (_draggedIndex != null) {
            _nodes[_draggedIndex!].position = _toWorld(d.localPosition);
            _nodes[_draggedIndex!].velocity = Offset.zero;
          } else {
            _panOffset += d.delta;
          }
          setState(() {});
        },
        onPanEnd: (_) => _draggedIndex = null,
        onTapUp: (d) {
          final idx = _hitTest(d.localPosition);
          if (idx != null) {
            _toggleCollapse(idx);
          }
        },
        // Long press for actions (mark done, add subtask, etc.)
        onLongPressStart: (d) {
          final idx = _hitTest(d.localPosition);
          if (idx != null) {
            widget.onNodeTap?.call(_nodes[idx].treeNode.task);
          }
        },
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.2),
              radius: 1.4,
              colors: [
                Color(0xFF151929),
                Color(0xFF0F121C),
                Color(0xFF0B0D12),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Graph canvas
              CustomPaint(
                painter: _GraphPainter(
                  nodes: _nodes,
                  edges: _edges,
                  collapsed: _collapsed,
                  panOffset: _panOffset,
                  scale: _scale,
                  nodeColorFn: _nodeColor,
                  nodeRadiusFn: _nodeRadius,
                  elapsed: _elapsed,
                ),
                size: Size.infinite,
              ),
              // Hint text
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      context.l10n.treeHint,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

// ==========================================================================
// Data structures
// ==========================================================================

class _GraphNode {
  _GraphNode({
    required this.id,
    required this.treeNode,
    required this.position,
    this.isRoot = false,
    this.depth = 0,
  });

  final String id;
  final GoalTreeNode treeNode;
  Offset position;
  Offset velocity = Offset.zero;
  final bool isRoot;
  final int depth;
}

class _GraphEdge {
  const _GraphEdge({required this.from, required this.to});
  final int from;
  final int to;
}

// ==========================================================================
// Painter
// ==========================================================================

class _GraphPainter extends CustomPainter {
  _GraphPainter({
    required this.nodes,
    required this.edges,
    required this.collapsed,
    required this.panOffset,
    required this.scale,
    required this.nodeColorFn,
    required this.nodeRadiusFn,
    required this.elapsed,
  });

  final List<_GraphNode> nodes;
  final List<_GraphEdge> edges;
  final Set<String> collapsed;
  final Offset panOffset;
  final double scale;
  final Color Function(GoalTreeNode) nodeColorFn;
  final double Function(_GraphNode) nodeRadiusFn;
  final double elapsed;

  Offset _toScreen(Offset world) => world * scale + panOffset;

  @override
  void paint(Canvas canvas, Size size) {
    _drawEdges(canvas);
    _drawNodes(canvas);
  }

  void _drawEdges(Canvas canvas) {
    for (final edge in edges) {
      final a = _toScreen(nodes[edge.from].position);
      final b = _toScreen(nodes[edge.to].position);
      final fromColor = nodeColorFn(nodes[edge.from].treeNode);
      final toColor = nodeColorFn(nodes[edge.to].treeNode);

      // Animated pulse: alpha oscillates based on elapsed time
      final pulse = (math.sin(elapsed * 2.5 + edge.from * 0.7) + 1) / 2;
      final baseAlpha = 0.2 + pulse * 0.2;

      // Edge line
      final edgePaint = Paint()
        ..shader = LinearGradient(
          colors: [
            fromColor.withValues(alpha: baseAlpha),
            toColor.withValues(alpha: baseAlpha),
          ],
        ).createShader(Rect.fromPoints(a, b))
        ..strokeWidth = 1.5 + pulse * 0.8
        ..style = PaintingStyle.stroke;

      canvas.drawLine(a, b, edgePaint);

      // Glow layer
      final glowAlpha = 0.04 + pulse * 0.06;
      canvas.drawLine(
        a,
        b,
        Paint()
          ..shader = LinearGradient(
            colors: [
              fromColor.withValues(alpha: glowAlpha),
              toColor.withValues(alpha: glowAlpha),
            ],
          ).createShader(Rect.fromPoints(a, b))
          ..strokeWidth = 6 + pulse * 3
          ..style = PaintingStyle.stroke
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );

      // Traveling particle along edge
      final particleT = (elapsed * 0.4 + edge.from * 0.3) % 1.0;
      final particlePos = Offset.lerp(a, b, particleT)!;
      canvas.drawCircle(
        particlePos,
        2.0 * scale.clamp(0.5, 1.5),
        Paint()
          ..color = Color.lerp(fromColor, toColor, particleT)!
              .withValues(alpha: 0.5 + pulse * 0.3),
      );
    }
  }

  void _drawNodes(Canvas canvas) {
    for (int i = 0; i < nodes.length; i++) {
      final node = nodes[i];
      final pos = _toScreen(node.position);
      final color = nodeColorFn(node.treeNode);
      final isDone = node.treeNode.task.status == TaskStatus.done;
      final isActive = node.treeNode.task.status == TaskStatus.inProgress;
      final hasChildren = node.treeNode.children.isNotEmpty;
      final isCollapsed = collapsed.contains(node.id);
      final radius = nodeRadiusFn(node);

      // Outer glow -- pulses for active nodes
      if (isDone || isActive) {
        final glowPulse = isActive
            ? 0.08 + (math.sin(elapsed * 3.0 + i * 1.2) + 1) / 2 * 0.1
            : 0.15;
        canvas.drawCircle(
          pos,
          radius + 10 * scale,
          Paint()
            ..color = color.withValues(alpha: glowPulse)
            ..maskFilter = MaskFilter.blur(
              BlurStyle.normal,
              isDone ? 18 : 14,
            ),
        );
      }

      // Node fill
      canvas.drawCircle(
        pos,
        radius,
        Paint()..color = color.withValues(alpha: isDone ? 0.18 : 0.06),
      );

      // Node border
      canvas.drawCircle(
        pos,
        radius,
        Paint()
          ..color = color.withValues(alpha: isDone ? 0.85 : 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (node.isRoot ? 2.5 : 1.8) * scale.clamp(0.5, 1.5),
      );

      // Progress arc for parent nodes
      if (hasChildren) {
        final progress = node.treeNode.progress;
        canvas.drawArc(
          Rect.fromCircle(center: pos, radius: radius - 3 * scale),
          -math.pi / 2,
          2 * math.pi * progress,
          false,
          Paint()
            ..color = color.withValues(alpha: 0.75)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5 * scale.clamp(0.5, 1.5)
            ..strokeCap = StrokeCap.round,
        );
      }

      // Collapse indicator (small +/- badge)
      if (hasChildren) {
        final badgeRadius = 7.0 * scale.clamp(0.5, 1.3);
        final badgePos = Offset(
          pos.dx + radius * 0.7,
          pos.dy - radius * 0.7,
        );
        canvas.drawCircle(
          badgePos,
          badgeRadius,
          Paint()..color = const Color(0xFF171B28),
        );
        canvas.drawCircle(
          badgePos,
          badgeRadius,
          Paint()
            ..color = color.withValues(alpha: 0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );

        // + or - symbol
        final symbolSize = badgeRadius * 0.55;
        final symbolPaint = Paint()
          ..color = color.withValues(alpha: 0.9)
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round;

        // Horizontal line (always)
        canvas.drawLine(
          Offset(badgePos.dx - symbolSize, badgePos.dy),
          Offset(badgePos.dx + symbolSize, badgePos.dy),
          symbolPaint,
        );
        // Vertical line (only if collapsed = show +)
        if (isCollapsed) {
          canvas.drawLine(
            Offset(badgePos.dx, badgePos.dy - symbolSize),
            Offset(badgePos.dx, badgePos.dy + symbolSize),
            symbolPaint,
          );
        }
      }

      // Check mark for completed leaf nodes
      if (isDone && !hasChildren) {
        _drawCheck(canvas, pos, radius * 0.4, color);
      }

      // Label
      final labelStyle = TextStyle(
        color: isDone
            ? color.withValues(alpha: 0.95)
            : isActive
                ? Colors.white.withValues(alpha: 0.9)
                : Colors.white.withValues(alpha: 0.5),
        fontSize: (node.isRoot ? 12 : 10) * scale.clamp(0.5, 1.5),
        fontWeight: node.isRoot ? FontWeight.w700 : FontWeight.w500,
        letterSpacing: 0.2,
      );

      final tp = TextPainter(
        text: TextSpan(text: node.treeNode.task.title, style: labelStyle),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        maxLines: 2,
        ellipsis: '...',
      )..layout(maxWidth: 120 * scale.clamp(0.5, 1.8));

      tp.paint(
        canvas,
        Offset(pos.dx - tp.width / 2, pos.dy + radius + 6 * scale),
      );

      // Progress % inside parent nodes
      if (hasChildren && node.treeNode.progress > 0) {
        final pct = '${(node.treeNode.progress * 100).round()}%';
        final pctStyle = TextStyle(
          color: color.withValues(alpha: isDone ? 1.0 : 0.7),
          fontSize: (node.isRoot ? 12 : 9) * scale.clamp(0.5, 1.5),
          fontWeight: FontWeight.w800,
        );
        final pctTp = TextPainter(
          text: TextSpan(text: pct, style: pctStyle),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
        )..layout();
        pctTp.paint(
          canvas,
          Offset(pos.dx - pctTp.width / 2, pos.dy - pctTp.height / 2),
        );
      }
    }
  }

  void _drawCheck(Canvas canvas, Offset center, double size, Color color) {
    final path = Path()
      ..moveTo(center.dx - size * 0.5, center.dy)
      ..lineTo(center.dx - size * 0.1, center.dy + size * 0.4)
      ..lineTo(center.dx + size * 0.5, center.dy - size * 0.35);

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * scale.clamp(0.5, 1.5)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_GraphPainter old) => true;
}
