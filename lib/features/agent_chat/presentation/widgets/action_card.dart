import 'package:flutter/material.dart';

import 'package:focusflow/app/theme/app_theme.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';

/// Shows one agent tool call: what it does, whether it worked, and a confirm
/// button for deletions.
class ActionCard extends StatelessWidget {
  const ActionCard({
    required this.functionCall,
    this.result,
    this.onTap,
    this.onConfirmDelete,
    super.key,
  });

  final AgentFunctionCall functionCall;

  /// Null while the tool is still running.
  final String? result;
  final VoidCallback? onTap;
  final VoidCallback? onConfirmDelete;

  bool get _failed => result?.startsWith('Error:') ?? false;
  bool get _awaitingConfirm =>
      functionCall.name == 'delete_task' &&
      (result?.startsWith('Waiting') ?? false);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (icon, label) = _describe(context.l10n);

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: scheme.primary),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: theme.textTheme.bodySmall),
                    if (_failed)
                      Text(
                        result!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.error,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (_awaitingConfirm && onConfirmDelete != null)
                FilledButton(
                  onPressed: onConfirmDelete,
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(context.l10n.delete),
                )
              else if (result == null)
                const SizedBox.square(
                  dimension: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(
                  _failed ? Icons.error_outline : Icons.check,
                  size: 16,
                  color: _failed ? scheme.error : AppColors.success,
                ),
            ],
          ),
        ),
      ),
    );
  }

  (IconData, String) _describe(AppLocalizations l10n) {
    final args = functionCall.arguments;
    final title = '${args['title'] ?? l10n.untitled}';
    final date = args['date'] as String?;
    final blocks = (args['blocks'] as List?)?.length ?? 0;
    return switch (functionCall.name) {
      'list_tasks' => (Icons.search, l10n.actListTasks),
      'create_task' => (Icons.add_task, l10n.actAddTask(title)),
      'update_task' => (
          Icons.edit_note,
          args['title'] != null
              ? l10n.actUpdateTask(title)
              : l10n.actUpdateATask,
        ),
      'delete_task' => (
          Icons.delete_outline,
          // Name the task, so the user knows what they are approving.
          switch (
              RegExp('(Deleted|deleting) "(.*)"').firstMatch(result ?? '')) {
            final match? when match.group(1) == 'Deleted' =>
              l10n.actDeleted(match.group(2)!),
            final match? => l10n.actDeleteConfirm(match.group(2)!),
            null => l10n.actDeleteATask,
          },
        ),
      'get_schedule' => (
          Icons.calendar_today,
          date == null ? l10n.actCheckedCalendar : l10n.actCheckedDate(date),
        ),
      'plan_day' => (
          Icons.auto_awesome,
          date == null
              ? l10n.actPlanDay(blocks)
              : l10n.actPlanDate(blocks, date),
        ),
      'create_goal' => (Icons.account_tree_outlined, l10n.actBreakDown(title)),
      'start_pomodoro' => (Icons.timer_outlined, l10n.actStartTimer),
      'get_progress' => (Icons.insights, l10n.actProgress),
      'remember' => (
          Icons.bookmark_add_outlined,
          l10n.actRemember('${args['fact']}')
        ),
      'forget' => (Icons.bookmark_remove_outlined, l10n.actForget),
      _ => (Icons.smart_toy_outlined, functionCall.name),
    };
  }
}
