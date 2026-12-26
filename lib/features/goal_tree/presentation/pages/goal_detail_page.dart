import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/app/theme/app_theme.dart';
import 'package:focusflow/app/router/app_router.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/goal_tree/presentation/states/goal_tree_state.dart';
import 'package:focusflow/features/goal_tree/presentation/view_models/goal_tree_view_model.dart';
import 'package:focusflow/features/goal_tree/presentation/widgets/tree_view.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/domain/repositories/task_repository.dart';

class GoalDetailPage extends ConsumerWidget {
  const GoalDetailPage({required this.goalId, super.key});

  final String goalId;

  static const _bg = Color(0xFF0B0D12);
  static const _surface = Color(0xFF171B28);
  static const _doneGlow = Color(0xFF3DD68C);
  static const _activeGlow = Color(0xFFFFB454);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(goalDetailViewmodelProvider(goalId));
    final theme = Theme.of(context);

    return Theme(
      data: AppTheme.dark,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          surfaceTintColor: Colors.transparent,
          foregroundColor: Colors.white.withValues(alpha: 0.9),
          title: switch (state) {
            GoalDetailLoaded(:final goal) => Text(
                goal.task.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            _ => Text(context.l10n.goal),
          },
          actions: [
            if (state is GoalDetailLoaded)
              IconButton(
                icon: Icon(
                  Icons.refresh_rounded,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
                onPressed: () => ref
                    .read(goalDetailViewmodelProvider(goalId).notifier)
                    .refresh(),
              ),
          ],
        ),
        body: switch (state) {
          GoalDetailInitial() || GoalDetailLoading() => const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF8B7CFF),
                strokeWidth: 2,
              ),
            ),
          GoalDetailError(:final message) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline,
                      size: 48, color: Colors.red.shade300),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    style:
                        TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                  ),
                ],
              ),
            ),
          GoalDetailLoaded(:final goal) => Column(
              children: [
                // Progress header
                _ProgressHeader(
                  progress: goal.progress,
                  completed: goal.completedTasks,
                  total: goal.totalTasks,
                  onAddTask: () => _showAddTaskDialog(context, ref, goalId),
                ),
                // Tree view
                Expanded(
                  child: GoalTreeView(
                    root: goal,
                    onNodeTap: (task) => _showTaskActions(context, ref, task),
                  ),
                ),
              ],
            ),
        },
      ),
    );
  }

  void _showTaskActions(BuildContext context, WidgetRef ref, TaskEntity task) {
    final isDone = task.status == TaskStatus.done;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Title
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone ? _doneGlow : _activeGlow,
                        boxShadow: [
                          BoxShadow(
                            color: (isDone ? _doneGlow : _activeGlow)
                                .withValues(alpha: 0.4),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: Colors.white.withValues(alpha: 0.06),
              ),
              if (!isDone)
                _SheetAction(
                  icon: Icons.check_circle_rounded,
                  iconColor: _doneGlow,
                  label: context.l10n.markDone,
                  onTap: () async {
                    Navigator.pop(ctx);
                    final repo = getIt<TaskRepository>();
                    await repo.updateTask(task.copyWith(
                      status: TaskStatus.done,
                      updatedAt: DateTime.now(),
                    ));
                    ref
                        .read(goalDetailViewmodelProvider(goalId).notifier)
                        .refresh();
                  },
                ),
              if (isDone)
                _SheetAction(
                  icon: Icons.undo_rounded,
                  iconColor: _activeGlow,
                  label: context.l10n.reopenTask,
                  onTap: () async {
                    Navigator.pop(ctx);
                    final repo = getIt<TaskRepository>();
                    await repo.updateTask(task.copyWith(
                      status: TaskStatus.todo,
                      updatedAt: DateTime.now(),
                    ));
                    ref
                        .read(goalDetailViewmodelProvider(goalId).notifier)
                        .refresh();
                  },
                ),
              _SheetAction(
                icon: Icons.add_task_rounded,
                iconColor: const Color(0xFF8B7CFF),
                label: context.l10n.addSubtask,
                onTap: () {
                  Navigator.pop(ctx);
                  _showAddTaskDialog(context, ref, task.id);
                },
              ),
              _SheetAction(
                icon: Icons.edit_rounded,
                iconColor: Colors.white.withValues(alpha: 0.5),
                label: context.l10n.editInTasks,
                onTap: () {
                  Navigator.pop(ctx);
                  context.push(
                    AppRoutes.taskDetail.replaceFirst(':id', task.id),
                  );
                },
              ),
              Divider(
                height: 1,
                color: Colors.white.withValues(alpha: 0.06),
              ),
              _SheetAction(
                icon: Icons.delete_outline_rounded,
                iconColor: Colors.red.shade300,
                label: task.isGoal
                    ? context.l10n.deleteGoal
                    : context.l10n.removeTask,
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmDelete(context, ref, task);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, TaskEntity task) async {
    final hasChildren = await _countChildren(task.id) > 0;
    final isGoal = task.isGoal;
    if (!context.mounted) return;
    final l10n = context.l10n;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: Colors.red.withValues(alpha: 0.15),
            ),
          ),
          title: Text(
            (isGoal ? l10n.deleteGoalTitle : l10n.removeTaskTitle)
                .toUpperCase(),
            style: TextStyle(
              color: Colors.red.shade300,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              fontSize: 16,
            ),
          ),
          content: Text(
            hasChildren
                ? l10n.deleteWithSubtasksMessage(task.title)
                : l10n.deleteForeverMessage(task.title),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white.withValues(alpha: 0.5),
              ),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(isGoal ? l10n.deleteGoal : l10n.remove),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final repo = getIt<TaskRepository>();
      await repo.deleteTask(task.id);

      if (isGoal && context.mounted) {
        context.pop();
      } else {
        ref.read(goalDetailViewmodelProvider(goalId).notifier).refresh();
      }
    }
  }

  Future<int> _countChildren(String parentId) async {
    final repo = getIt<TaskRepository>();
    final result = await repo.getChildTasks(parentId);
    return result.fold((_) => 0, (children) => children.length);
  }

  Future<void> _showAddTaskDialog(
      BuildContext context, WidgetRef ref, String parentId) async {
    final titleController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          title: Text(
            context.l10n.addTask.toUpperCase(),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              fontSize: 16,
            ),
          ),
          content: TextField(
            controller: titleController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: context.l10n.taskName,
              labelStyle: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 13,
              ),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF8B7CFF),
                ),
              ),
            ),
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white.withValues(alpha: 0.5),
              ),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF8B7CFF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(context.l10n.add),
            ),
          ],
        );
      },
    );

    if (result == true && titleController.text.trim().isNotEmpty) {
      final now = DateTime.now();
      final task = TaskEntity(
        id: const Uuid().v4(),
        title: titleController.text.trim(),
        priority: Priority.medium,
        status: TaskStatus.todo,
        parentTaskId: parentId,
        createdAt: now,
        updatedAt: now,
      );

      final repo = getIt<TaskRepository>();
      await repo.createTask(task);
      ref.read(goalDetailViewmodelProvider(goalId).notifier).refresh();
    }

    titleController.dispose();
  }
}

// -- Sub-widgets -----------------------------------------------------------

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.progress,
    required this.completed,
    required this.total,
    required this.onAddTask,
  });

  final double progress;
  final int completed;
  final int total;
  final VoidCallback onAddTask;

  @override
  Widget build(BuildContext context) {
    final isDone = progress >= 1.0;
    final accent = isDone ? const Color(0xFF3DD68C) : const Color(0xFFFFB454);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF13161F),
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withValues(alpha: 0.05),
          ),
        ),
      ),
      child: Row(
        children: [
          // Mini progress ring
          SizedBox(
            width: 36,
            height: 36,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 3,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  color: accent,
                ),
                if (progress > 0)
                  Text(
                    '${(progress * 100).round()}',
                    style: TextStyle(
                      color: accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          // Stats
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.completedOf(completed, total),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: SizedBox(
                    height: 4,
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.white.withValues(alpha: 0.06),
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          // Add button
          SizedBox(
            height: 34,
            child: OutlinedButton.icon(
              onPressed: onAddTask,
              icon: const Icon(Icons.add_rounded, size: 16),
              label: Text(context.l10n.task),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white.withValues(alpha: 0.6),
                side: BorderSide(
                  color: Colors.white.withValues(alpha: 0.12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor, size: 22),
      title: Text(
        label,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.85),
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      dense: true,
    );
  }
}
