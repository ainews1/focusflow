import 'dart:async';

import 'package:flutter/material.dart';

import 'package:focusflow/core/constants/app_constants.dart';
import 'package:focusflow/features/calendar/domain/entities/calendar_entity.dart';
import 'package:focusflow/features/calendar/presentation/widgets/time_block_widget.dart';

class DayTimelineView extends StatefulWidget {
  const DayTimelineView({
    required this.date,
    required this.timeBlocks,
    this.onBlockTap,
    this.onBlockMoved,
    this.onEmptySlotTap,
    super.key,
  });

  final DateTime date;
  final List<TimeBlock> timeBlocks;
  final void Function(TimeBlock block)? onBlockTap;
  final void Function(String id, DateTime newStart, DateTime newEnd)?
      onBlockMoved;
  final void Function(DateTime slotTime)? onEmptySlotTap;

  @override
  State<DayTimelineView> createState() => _DayTimelineViewState();
}

class _DayTimelineViewState extends State<DayTimelineView> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Refresh every minute for the current time indicator.
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static const _startHour = AppConstants.calendarStartHour;
  static const _endHour = AppConstants.calendarEndHour;
  static const _slotHeight = AppConstants.timeSlotHeight;
  static const _totalHours = _endHour - _startHour + 1;

  double _timeToOffset(DateTime time) {
    final hours = time.hour + time.minute / 60.0 - _startHour;
    return hours.clamp(0, _totalHours.toDouble()) * _slotHeight;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final isToday = widget.date.year == now.year &&
        widget.date.month == now.month &&
        widget.date.day == now.day;

    return SingleChildScrollView(
      child: SizedBox(
        height: _totalHours * _slotHeight,
        child: Stack(
          children: [
            // Hourly grid lines and labels.
            for (var hour = _startHour; hour <= _endHour; hour++)
              Positioned(
                top: (hour - _startHour) * _slotHeight,
                left: 0,
                right: 0,
                child: _HourRow(
                  hour: hour,
                  onTap: widget.onEmptySlotTap != null
                      ? () => widget.onEmptySlotTap!(
                            DateTime(
                              widget.date.year,
                              widget.date.month,
                              widget.date.day,
                              hour,
                            ),
                          )
                      : null,
                ),
              ),

            // Time blocks.
            for (final block in widget.timeBlocks)
              TimeBlockWidget(
                block: block,
                topOffset: _timeToOffset(block.startTime),
                height: (_timeToOffset(block.endTime) -
                        _timeToOffset(block.startTime))
                    .clamp(24, _totalHours * _slotHeight),
                onTap: widget.onBlockTap != null
                    ? () => widget.onBlockTap!(block)
                    : null,
                onDragEnd: widget.onBlockMoved != null
                    ? (details) {
                        final duration =
                            block.endTime.difference(block.startTime);
                        final dy = details.offset.dy;
                        final minutesDelta =
                            (dy / _slotHeight * 60).round();
                        final newStart = block.startTime
                            .add(Duration(minutes: minutesDelta));
                        final newEnd = newStart.add(duration);
                        widget.onBlockMoved!(block.id, newStart, newEnd);
                      }
                    : null,
              ),

            // Current time indicator.
            if (isToday &&
                now.hour >= _startHour &&
                now.hour <= _endHour)
              Positioned(
                top: _timeToOffset(now),
                left: 48,
                right: 0,
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HourRow extends StatelessWidget {
  const _HourRow({required this.hour, this.onTap});

  final int hour;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = _formatHour(hour);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: SizedBox(
        height: AppConstants.timeSlotHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 48,
              child: Padding(
                padding: const EdgeInsets.only(right: 8, top: 0),
                child: Text(
                  label,
                  textAlign: TextAlign.right,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: theme.colorScheme.outlineVariant.withOpacity(0.5),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatHour(int hour) {
    if (hour == 0 || hour == 12) {
      return '${hour == 0 ? 12 : 12} ${hour < 12 ? 'AM' : 'PM'}';
    }
    return '${hour > 12 ? hour - 12 : hour} ${hour < 12 ? 'AM' : 'PM'}';
  }
}
