import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/l10n/app_localizations.dart';

extension PriorityLabel on Priority {
  String label(AppLocalizations l10n) => switch (this) {
        Priority.low => l10n.priorityLow,
        Priority.medium => l10n.priorityMedium,
        Priority.high => l10n.priorityHigh,
        Priority.critical => l10n.priorityCritical,
      };
}

extension TaskStatusLabel on TaskStatus {
  String label(AppLocalizations l10n) => switch (this) {
        TaskStatus.todo => l10n.statusTodo,
        TaskStatus.inProgress => l10n.statusInProgress,
        TaskStatus.done => l10n.statusDone,
      };
}
