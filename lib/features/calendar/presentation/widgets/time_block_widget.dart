import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:focusflow/features/calendar/domain/entities/calendar_entity.dart';

class TimeBlockWidget extends StatelessWidget {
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
  final void Function(DraggableDetails details)? onDragEnd;

  @override
  Widget build(BuildContext context) {
    final blockColor = Color(block.color);
    final timeFormat = DateFormat.jm();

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
                  color: blockColor,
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
                    color: blockColor.withOpacity(0.8),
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
        child: LongPressDraggable<TimeBlock>(
          data: block,
          feedback: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: MediaQuery.of(context).size.width - 80,
              height: height,
              child: child,
            ),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: child),
          onDragEnd: onDragEnd,
          child: child,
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
