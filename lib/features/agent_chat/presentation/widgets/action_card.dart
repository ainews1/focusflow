import 'package:flutter/material.dart';

import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';

/// Compact card that visualises an executed agent function call.
///
/// Displays an icon and a human-readable description derived from the
/// [AgentFunctionCall]. An optional [onTap] callback can be used to navigate
/// to the affected entity (e.g. a task detail page).
class ActionCard extends StatelessWidget {
  const ActionCard({
    required this.functionCall,
    this.onTap,
    super.key,
  });

  final AgentFunctionCall functionCall;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: colorScheme.tertiaryContainer.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colorScheme.outline.withOpacity(0.2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _iconForFunction(functionCall.name),
              size: 18,
              color: colorScheme.tertiary,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                _descriptionForFunction(functionCall),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onTertiaryContainer,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right,
                size: 16,
                color: colorScheme.onTertiaryContainer.withOpacity(0.6),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _iconForFunction(String name) {
    return switch (name) {
      'create_task' => Icons.add_task,
      'update_task' => Icons.edit_note,
      'delete_task' => Icons.delete_outline,
      'search_tasks' => Icons.search,
      'get_tasks_for_date' => Icons.calendar_today,
      'start_pomodoro' => Icons.timer,
      'get_daily_summary' => Icons.summarize,
      'suggest_schedule' => Icons.auto_awesome,
      _ => Icons.smart_toy_outlined,
    };
  }

  String _descriptionForFunction(AgentFunctionCall call) {
    final args = call.arguments;
    return switch (call.name) {
      'create_task' => 'Created task: ${args['title'] ?? 'Untitled'}',
      'update_task' => 'Updated task ${args['task_id'] ?? ''}',
      'delete_task' => 'Deleted task ${args['task_id'] ?? ''}',
      'search_tasks' => 'Searched tasks: "${args['query'] ?? ''}"',
      'get_tasks_for_date' => 'Fetched schedule for ${args['date'] ?? 'today'}',
      'start_pomodoro' => args['task_id'] != null
          ? 'Started pomodoro for task ${args['task_id']}'
          : 'Started a pomodoro session',
      'get_daily_summary' => 'Retrieved daily summary',
      'suggest_schedule' =>
        'Suggested schedule for ${args['date'] ?? 'today'}',
      _ => 'Executed ${call.name}',
    };
  }
}
