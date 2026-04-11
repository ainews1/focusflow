import 'package:flutter/material.dart';

import 'package:focusflow/core/extensions/date_extensions.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';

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
  final VoidCallback onDelete;
  final VoidCallback onStatusToggle;

  Color _priorityColor(Priority priority) => switch (priority) {
        Priority.low => Colors.green,
        Priority.medium => Colors.orange,
        Priority.high => Colors.redAccent,
        Priority.critical => Colors.red.shade900,
      };

  String _priorityLabel(Priority priority) => switch (priority) {
        Priority.low => 'Low',
        Priority.medium => 'Medium',
        Priority.high => 'High',
        Priority.critical => 'Critical',
      };

  IconData _statusIcon(TaskStatus status) => switch (status) {
        TaskStatus.todo => Icons.radio_button_unchecked,
        TaskStatus.inProgress => Icons.timelapse,
        TaskStatus.done => Icons.check_circle,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: colorScheme.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_outline, color: colorScheme.onError),
      ),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Status checkbox
                IconButton(
                  icon: Icon(
                    _statusIcon(task.status),
                    color: task.status == TaskStatus.done
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  onPressed: onStatusToggle,
                ),
                const SizedBox(width: 8),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title row with priority badge
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                decoration: task.status == TaskStatus.done
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _PriorityBadge(
                            label: _priorityLabel(task.priority),
                            color: _priorityColor(task.priority),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Meta row
                      Row(
                        children: [
                          // Due date
                          if (task.dueDate != null) ...[
                            Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: task.dueDate!.isPast
                                  ? colorScheme.error
                                  : colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              task.dueDate!.formatted,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: task.dueDate!.isPast
                                    ? colorScheme.error
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          // Pomodoro count
                          Icon(
                            Icons.timer_outlined,
                            size: 14,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${task.completedPomodoros}/${task.estimatedPomodoros}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                          // Tags
                          ...task.tags.take(3).map(
                                (tag) => Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: _TagChip(tag: tag),
                                ),
                              ),
                          if (task.tags.length > 3)
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: Text(
                                '+${task.tags.length - 3}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  const _PriorityBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.tag});

  final TagEntity tag;

  @override
  Widget build(BuildContext context) {
    final tagColor = Color(tag.color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: tagColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        tag.name,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: tagColor,
            ),
      ),
    );
  }
}
