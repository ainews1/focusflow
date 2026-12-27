import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:focusflow/app/router/app_router.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/presentation/intents/task_intents.dart';
import 'package:focusflow/features/task/presentation/states/task_state.dart';
import 'package:focusflow/features/task/presentation/viewmodels/task_list_viewmodel.dart';
import 'package:focusflow/features/task/presentation/widgets/task_card.dart';
import 'package:focusflow/features/task/presentation/widgets/today_header.dart';
import 'package:focusflow/shared/widgets/content_width.dart';
import 'package:focusflow/shared/widgets/language_button.dart';
import 'package:focusflow/shared/widgets/theme_button.dart';

class TaskListPage extends ConsumerStatefulWidget {
  const TaskListPage({super.key});

  @override
  ConsumerState<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends ConsumerState<TaskListPage> {
  bool _isSearching = false;
  final _searchController = TextEditingController();
  TaskStatus? _activeFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onIntent(TaskListIntent intent) {
    ref.read(taskListViewmodelProvider.notifier).handleIntent(intent);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(taskListViewmodelProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: context.l10n.search,
                  border: InputBorder.none,
                ),
                onChanged: (query) => _onIntent(TaskListIntent.search(query)),
              )
            : null,
        actions: [
          const ThemeButton(),
          const LanguageButton(),
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _onIntent(const TaskListIntent.load());
                }
              });
            },
          ),
        ],
      ),
      body: ContentWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_isSearching && MediaQuery.sizeOf(context).height > 560)
              const TodayHeader(),
            // Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _FilterChip(
                    label: context.l10n.all,
                    selected: _activeFilter == null,
                    onSelected: () {
                      setState(() => _activeFilter = null);
                      _onIntent(const TaskListIntent.filter(null));
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: context.l10n.statusTodo,
                    selected: _activeFilter == TaskStatus.todo,
                    onSelected: () {
                      setState(() => _activeFilter = TaskStatus.todo);
                      _onIntent(const TaskListIntent.filter(TaskStatus.todo));
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: context.l10n.statusInProgress,
                    selected: _activeFilter == TaskStatus.inProgress,
                    onSelected: () {
                      setState(() => _activeFilter = TaskStatus.inProgress);
                      _onIntent(
                          const TaskListIntent.filter(TaskStatus.inProgress));
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: context.l10n.statusDone,
                    selected: _activeFilter == TaskStatus.done,
                    onSelected: () {
                      setState(() => _activeFilter = TaskStatus.done);
                      _onIntent(const TaskListIntent.filter(TaskStatus.done));
                    },
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: switch (state) {
                TaskListInitial() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                TaskListLoading() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                TaskListError(:final message) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline,
                            size: 48, color: colorScheme.error),
                        const SizedBox(height: 16),
                        Text(message,
                            style: theme.textTheme.bodyLarge,
                            textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton.tonal(
                          onPressed: () =>
                              _onIntent(const TaskListIntent.load()),
                          child: Text(context.l10n.retry),
                        ),
                      ],
                    ),
                  ),
                TaskListLoaded(:final tasks) when tasks.isEmpty => _EmptyState(
                    onCreateTask: () => context
                        .push(AppRoutes.taskDetail.replaceFirst(':id', 'new')),
                  ),
                TaskListLoaded(:final tasks) => RefreshIndicator(
                    onRefresh: () async =>
                        _onIntent(const TaskListIntent.refresh()),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: TaskCard(
                            task: task,
                            onTap: () => context.push(
                              AppRoutes.taskDetail.replaceFirst(':id', task.id),
                            ),
                            onDelete: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text(context.l10n.actDeleteATask),
                                  content: Text(
                                    context.l10n
                                        .deleteForeverMessage(task.title),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: Text(context.l10n.cancel),
                                    ),
                                    FilledButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            Theme.of(context).colorScheme.error,
                                      ),
                                      child: Text(context.l10n.delete),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed == true) {
                                await ref
                                    .read(taskListViewmodelProvider.notifier)
                                    .handleIntent(
                                        TaskListIntent.delete(task.id));
                              }
                              return confirmed == true;
                            },
                            onStatusToggle: () => ref
                                .read(taskListViewmodelProvider.notifier)
                                .toggleStatus(task),
                          ),
                        );
                      },
                    ),
                  ),
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            context.push(AppRoutes.taskDetail.replaceFirst(':id', 'new')),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreateTask});

  final VoidCallback onCreateTask;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.task_alt,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.emptyTasksTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.emptyTasksBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreateTask,
              icon: const Icon(Icons.add),
              label: Text(context.l10n.createTask),
            ),
          ],
        ),
      ),
    );
  }
}
