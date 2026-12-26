import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:focusflow/app/theme/app_theme.dart';
import 'package:focusflow/core/extensions/date_extensions.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/presentation/task_labels.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    required this.task,
    required this.onTap,
    required this.onDelete,
    required this.onStatusToggle,
    super.key,
  });

  final TaskEntity task;
  final VoidCallback onTap;
  final Future<bool> Function() onDelete;
  final VoidCallback onStatusToggle;

  static Color priorityColor(Priority priority) => switch (priority) {
        Priority.low => AppColors.priorityLow,
        Priority.medium => AppColors.priorityMedium,
        Priority.high => AppColors.priorityHigh,
        Priority.critical => AppColors.priorityCritical,
      };

  IconData _statusIcon(TaskStatus status) => switch (status) {
        TaskStatus.todo => Icons.radio_button_unchecked,
        TaskStatus.inProgress => Icons.timelapse,
        TaskStatus.done => Icons.check_circle,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final time = DateFormat.jm(context.dateLocale);
    final scheme = theme.colorScheme;
    final done = task.status == TaskStatus.done;
    final due = task.dueDate;
    final start = task.scheduledStart;
    final accent = priorityColor(task.priority);
    // A date-only due date is overdue from the following day.
    final overdue =
        !done && due != null && due.isBefore(DateTime.now().startOfDay);
    final dueColor = overdue ? scheme.error : scheme.onSurfaceVariant;

    Widget meta(IconData icon, String label, [Color? color]) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color ?? scheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: color ?? scheme.onSurfaceVariant,
              ),
            ),
          ],
        );

    Widget pill(String label, Color color) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        );

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
          child: Row(
            children: [
              IconButton(
                tooltip: l10n.changeStatus,
                icon: Icon(
                  _statusIcon(task.status),
                  color: done ? AppColors.success : accent,
                ),
                onPressed: onStatusToggle,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 15,
                        color: done ? scheme.onSurfaceVariant : null,
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        pill(task.priority.label(l10n), accent),
                        if (due != null)
                          meta(
                            Icons.calendar_today,
                            due.isToday
                                ? l10n.today
                                : due.isTomorrow
                                    ? l10n.tomorrow
                                    : DateFormat.yMMMd(context.dateLocale)
                                        .format(due),
                            dueColor,
                          ),
                        if (start != null)
                          meta(
                            Icons.schedule,
                            start.isToday
                                ? time.format(start)
                                : '${DateFormat.E(context.dateLocale).format(start)} '
                                    '${time.format(start)}',
                          ),
                        meta(
                          Icons.timer_outlined,
                          '${task.completedPomodoros}/'
                          '${task.estimatedPomodoros}',
                        ),
                        for (final tag in task.tags.take(3))
                          pill(tag.name, Color(tag.color)),
                        if (task.tags.length > 3)
                          Text(
                            '+${task.tags.length - 3}',
                            style: theme.textTheme.labelSmall,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.delete,
                icon: Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                ),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
