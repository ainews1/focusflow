import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/agent_chat/presentation/ask_agent.dart';
import 'package:focusflow/features/calendar/domain/entities/calendar_entity.dart';
import 'package:focusflow/features/calendar/presentation/states/calendar_state.dart';
import 'package:focusflow/features/calendar/presentation/viewmodels/calendar_viewmodel.dart';
import 'package:focusflow/features/calendar/presentation/widgets/day_timeline_view.dart';
import 'package:focusflow/shared/widgets/content_width.dart';

class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarViewModelProvider);
    final viewModel = ref.read(calendarViewModelProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.calendar),
        actions: [
          TextButton.icon(
            onPressed: () {
              final day = switch (state) {
                CalendarLoaded(:final selectedDay) => selectedDay,
                _ => DateTime.now(),
              };
              askAgent(
                context,
                ref,
                context.l10n
                    .planDatePrompt(DateFormat('yyyy-MM-dd').format(day)),
              );
            },
            icon: const Icon(Icons.auto_awesome, size: 18),
            label: Text(context.l10n.planWithAi),
          ),
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: () => viewModel.selectDay(DateTime.now()),
          ),
        ],
      ),
      body: ContentWidth(
        maxWidth: 1100,
        child: switch (state) {
          CalendarInitial() || CalendarLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
          CalendarError(:final message) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline,
                      size: 48, color: theme.colorScheme.error),
                  const SizedBox(height: 16),
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => viewModel.loadMonth(DateTime.now()),
                    child: Text(context.l10n.retry),
                  ),
                ],
              ),
            ),
          CalendarLoaded(
            :final focusedDay,
            :final selectedDay,
            :final viewType,
            :final timeBlocks,
          ) =>
            Column(
              children: [
                // View type toggle.
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: SegmentedButton<CalendarViewType>(
                    segments: [
                      ButtonSegment(
                        value: CalendarViewType.month,
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(context.l10n.month),
                        ),
                        icon: const Icon(Icons.calendar_view_month),
                      ),
                      ButtonSegment(
                        value: CalendarViewType.week,
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(context.l10n.week),
                        ),
                        icon: const Icon(Icons.calendar_view_week),
                      ),
                      ButtonSegment(
                        value: CalendarViewType.day,
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(context.l10n.day),
                        ),
                        icon: const Icon(Icons.calendar_view_day),
                      ),
                    ],
                    selected: {viewType},
                    onSelectionChanged: (selected) =>
                        viewModel.changeView(selected.first),
                  ),
                ),

                // Calendar header (month/week views).
                if (viewType != CalendarViewType.day)
                  TableCalendar<TimeBlock>(
                    locale: context.dateLocale,
                    firstDay: DateTime.utc(2020),
                    lastDay: DateTime.utc(2030, 12, 31),
                    focusedDay: focusedDay,
                    selectedDayPredicate: (day) => isSameDay(day, selectedDay),
                    calendarFormat: viewType == CalendarViewType.week
                        ? CalendarFormat.week
                        : CalendarFormat.month,
                    startingDayOfWeek: StartingDayOfWeek.monday,
                    eventLoader: (day) => timeBlocks
                        .where((b) =>
                            b.startTime.year == day.year &&
                            b.startTime.month == day.month &&
                            b.startTime.day == day.day)
                        .toList(),
                    onDaySelected: (selected, focused) {
                      viewModel.selectDay(selected);
                    },
                    onPageChanged: (focused) {
                      viewModel.loadMonth(focused);
                    },
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                    ),
                    calendarStyle: CalendarStyle(
                      todayDecoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      markerDecoration: BoxDecoration(
                        color: theme.colorScheme.tertiary,
                        shape: BoxShape.circle,
                      ),
                      markerSize: 6,
                      markersMaxCount: 3,
                    ),
                  ),

                const Divider(height: 1),

                // Day timeline / task list.
                Expanded(
                  child: viewType == CalendarViewType.day ||
                          viewType == CalendarViewType.week
                      ? DayTimelineView(
                          date: selectedDay,
                          timeBlocks: _blocksForDay(timeBlocks, selectedDay),
                          onBlockMoved: viewModel.moveTimeBlock,
                        )
                      : _TaskListForDay(
                          blocks: _blocksForDay(timeBlocks, selectedDay),
                        ),
                ),
              ],
            ),
        },
      ),
    );
  }

  List<TimeBlock> _blocksForDay(List<TimeBlock> blocks, DateTime day) {
    return blocks
        .where((b) =>
            b.startTime.year == day.year &&
            b.startTime.month == day.month &&
            b.startTime.day == day.day)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }
}

class _TaskListForDay extends StatelessWidget {
  const _TaskListForDay({required this.blocks});

  final List<TimeBlock> blocks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (blocks.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_available,
                size: 48, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              context.l10n.noTasksScheduled,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    final time = DateFormat.jm(context.dateLocale);
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: blocks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final block = blocks[index];
        final blockColor = Color(block.color);

        return Card(
          child: ListTile(
            leading: Container(
              width: 4,
              height: 40,
              decoration: BoxDecoration(
                color: blockColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            title: Text(block.title),
            subtitle: Text(
              '${time.format(block.startTime)} – ${time.format(block.endTime)}',
            ),
          ),
        );
      },
    );
  }
}
