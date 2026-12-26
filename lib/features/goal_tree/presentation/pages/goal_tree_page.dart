import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/app/theme/app_theme.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/agent_chat/presentation/ask_agent.dart';
import 'package:focusflow/features/goal_tree/domain/entities/goal_tree_node.dart';
import 'package:focusflow/features/goal_tree/presentation/states/goal_tree_state.dart';
import 'package:focusflow/features/goal_tree/presentation/view_models/goal_tree_view_model.dart';
import 'package:focusflow/features/goal_tree/presentation/widgets/goal_card.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/domain/repositories/task_repository.dart';
import 'package:focusflow/shared/widgets/content_width.dart';

class GoalTreePage extends ConsumerWidget {
  const GoalTreePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(goalListViewmodelProvider);
    final theme = Theme.of(context);

    return Theme(
      data: AppTheme.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B0D12),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0B0D12),
          surfaceTintColor: Colors.transparent,
          title: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF3DD68C),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x8000E676),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  context.l10n.navGoals.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.5,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.tonalIcon(
                onPressed: () => _breakDownWithAi(context, ref),
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: Text(context.l10n.breakDownWithAi),
              ),
            ),
          ],
        ),
        body: ContentWidth(
          child: switch (state) {
            GoalListInitial() || GoalListLoading() => const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF8B7CFF),
                  strokeWidth: 2,
                ),
              ),
            GoalListError(:final message) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline,
                        size: 48, color: Colors.red.shade300),
                    const SizedBox(height: 16),
                    Text(
                      message,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => ref
                          .read(goalListViewmodelProvider.notifier)
                          .loadGoals(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(context.l10n.retry),
                    ),
                  ],
                ),
              ),
            GoalListLoaded(:final goals) when goals.isEmpty => _EmptyState(
                onCreateGoal: () => _showCreateGoalDialog(context, ref),
              ),
            GoalListLoaded(:final goals) => RefreshIndicator(
                color: const Color(0xFF3DD68C),
                backgroundColor: const Color(0xFF171B28),
                onRefresh: () async =>
                    ref.read(goalListViewmodelProvider.notifier).loadGoals(),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: goals.length,
                  itemBuilder: (context, index) {
                    final goal = goals[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GoalCard(
                        goal: goal,
                        index: index,
                        onTap: () async {
                          await context.push('/goals/${goal.task.id}');
                          if (context.mounted) {
                            await ref
                                .read(goalListViewmodelProvider.notifier)
                                .loadGoals();
                          }
                        },
                        onLongPress: () =>
                            _confirmDeleteGoal(context, ref, goal),
                      ),
                    );
                  },
                ),
              ),
          },
        ),
        floatingActionButton: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF8B7CFF).withValues(alpha: 0.4),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: FloatingActionButton(
            onPressed: () => _showCreateGoalDialog(context, ref),
            backgroundColor: const Color(0xFF8B7CFF),
            foregroundColor: Colors.white,
            child: const Icon(Icons.add_rounded, size: 28),
          ),
        ),
      ),
    );
  }

  Future<void> _breakDownWithAi(BuildContext context, WidgetRef ref) async {
    var goal = '';
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.goalQuestion),
        content: TextField(
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: context.l10n.goalHint,
          ),
          onChanged: (text) => goal = text.trim(),
          onSubmitted: (_) => Navigator.pop(ctx, goal),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, goal),
            child: Text(context.l10n.breakDown),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty || !context.mounted) return;
    askAgent(
      context,
      ref,
      context.l10n.breakDownPrompt(result),
    );
  }

  Future<void> _confirmDeleteGoal(
      BuildContext context, WidgetRef ref, GoalTreeNode goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF171B28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.red.withValues(alpha: 0.15)),
          ),
          title: Text(
            context.l10n.deleteGoalTitle.toUpperCase(),
            style: TextStyle(
              color: Colors.red.shade300,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              fontSize: 16,
            ),
          ),
          content: Text(
            context.l10n.deleteWithSubtasksMessage(goal.task.title),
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
              child: Text(context.l10n.delete),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final repo = getIt<TaskRepository>();
      await repo.deleteTask(goal.task.id);
      ref.read(goalListViewmodelProvider.notifier).loadGoals();
    }
  }

  Future<void> _showCreateGoalDialog(
      BuildContext context, WidgetRef ref) async {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF171B28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          title: Text(
            context.l10n.newGoal.toUpperCase(),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              fontSize: 16,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: context.l10n.goalQuestion,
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
              const SizedBox(height: 14),
              TextField(
                controller: descController,
                style: const TextStyle(color: Colors.white70),
                decoration: InputDecoration(
                  labelText: context.l10n.descriptionOptional,
                  labelStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.3),
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.03),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF8B7CFF),
                    ),
                  ),
                ),
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
              ),
            ],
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
              child: Text(context.l10n.create),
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
        description: descController.text.trim().isEmpty
            ? null
            : descController.text.trim(),
        priority: Priority.medium,
        status: TaskStatus.todo,
        isGoal: true,
        createdAt: now,
        updatedAt: now,
      );

      final repo = getIt<TaskRepository>();
      await repo.createTask(task);
      ref.read(goalListViewmodelProvider.notifier).loadGoals();
    }

    titleController.dispose();
    descController.dispose();
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreateGoal});

  final VoidCallback onCreateGoal;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Glowing orbit icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF8B7CFF).withValues(alpha: 0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8B7CFF).withValues(alpha: 0.15),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Icon(
                Icons.auto_awesome_outlined,
                size: 36,
                color: const Color(0xFF8B7CFF).withValues(alpha: 0.7),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(
                  end: 1.06,
                  duration: 2500.ms,
                  curve: Curves.easeInOut,
                ),
            const SizedBox(height: 28),
            Text(
              context.l10n.goalsEmptyTitle,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.goalsEmptyBody,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 14,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: onCreateGoal,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(context.l10n.createGoal),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF8B7CFF),
                side: const BorderSide(color: Color(0xFF8B7CFF)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
