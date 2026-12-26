import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/calendar/domain/entities/calendar_entity.dart';

class TimeBlockWidget extends StatefulWidget {
  const TimeBlockWidget({
    required this.block,
    required this.topOffset,
    required this.height,
    this.onTap,
    this.onDragEnd,
    super.key,
  });

  final TimeBlock block;
  final double topOffset;
  final double height;
  final VoidCallback? onTap;

  /// Receives the vertical distance the block was dragged.
  final void Function(double dy)? onDragEnd;

  @override
  State<TimeBlockWidget> createState() => _TimeBlockWidgetState();
}

class _TimeBlockWidgetState extends State<TimeBlockWidget> {
  double _dragOriginY = 0;
  final _blockKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final block = widget.block;
    final height = widget.height;
    final topOffset = widget.topOffset;
    final onTap = widget.onTap;
    final onDragEnd = widget.onDragEnd;
    final scheme = Theme.of(context).colorScheme;
    final blockColor = Color(block.color);
    final timeFormat = DateFormat.jm(context.dateLocale);

    final child = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: double.infinity,
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: blockColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border(
              left: BorderSide(color: blockColor, width: 3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                block.title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: scheme.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (height > 30)
                Text(
                  '${timeFormat.format(block.startTime)} – '
                  '${timeFormat.format(block.endTime)}',
                  style: TextStyle(
                    fontSize: 10,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (onDragEnd != null) {
      return Positioned(
        top: topOffset,
        left: 56,
        right: 8,
        child: LayoutBuilder(
          key: _blockKey,
          builder: (context, constraints) => LongPressDraggable<TimeBlock>(
            data: block,
            feedback: Material(
              color: Colors.transparent,
              child: SizedBox(
                width: constraints.maxWidth,
                height: height,
                child: child,
              ),
            ),
            childWhenDragging: Opacity(opacity: 0.3, child: child),
            onDragStarted: () {
              final box =
                  _blockKey.currentContext?.findRenderObject() as RenderBox?;
              _dragOriginY = box?.localToGlobal(Offset.zero).dy ?? 0;
            },
            onDragEnd: (details) => onDragEnd(details.offset.dy - _dragOriginY),
            child: child,
          ),
        ),
      );
    }

    return Positioned(
      top: topOffset,
      left: 56,
      right: 8,
      child: child,
    );
  }
}
