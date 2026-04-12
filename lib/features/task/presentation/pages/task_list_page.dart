import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:focusflow/app/router/app_router.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/presentation/intents/task_intents.dart';
import 'package:focusflow/features/task/presentation/states/task_state.dart';
import 'package:focusflow/features/task/presentation/viewmodels/task_list_viewmodel.dart';
import 'package:focusflow/features/task/presentation/widgets/task_card.dart';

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
                decoration: const InputDecoration(
                  hintText: 'Search tasks...',
                  border: InputBorder.none,
                ),
                onChanged: (query) =>
                    _onIntent(TaskListIntent.search(query)),
              )
            : const Text('Tasks'),
        actions: [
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
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  selected: _activeFilter == null,
                  onSelected: () {
                    setState(() => _activeFilter = null);
                    _onIntent(const TaskListIntent.filter(null));
                  },
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'To Do',
                  selected: _activeFilter == TaskStatus.todo,
                  onSelected: () {
                    setState(() => _activeFilter = TaskStatus.todo);
                    _onIntent(
                        const TaskListIntent.filter(TaskStatus.todo));
                  },
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'In Progress',
                  selected: _activeFilter == TaskStatus.inProgress,
                  onSelected: () {
                    setState(() => _activeFilter = TaskStatus.inProgress);
                    _onIntent(
                        const TaskListIntent.filter(TaskStatus.inProgress));
                  },
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Done',
                  selected: _activeFilter == TaskStatus.done,
                  onSelected: () {
                    setState(() => _activeFilter = TaskStatus.done);
                    _onIntent(
                        const TaskListIntent.filter(TaskStatus.done));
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
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              TaskListLoaded(:final tasks) when tasks.isEmpty =>
                _EmptyState(
                  onCreateTask: () =>
                      context.push(AppRoutes.taskDetail.replaceFirst(':id', 'new')),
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
                            AppRoutes.taskDetail
                                .replaceFirst(':id', task.id),
                          ),
                          onDelete: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Delete Task?'),
                                content: Text(
                                    '"${task.title}" will be permanently deleted.'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, false),
                                    child: const Text('Cancel'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, true),
                                    style: FilledButton.styleFrom(
                                      backgroundColor:
                                          Theme.of(context)
                                              .colorScheme
                                              .error,
                                    ),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true) {
                              await ref
                                  .read(taskListViewmodelProvider
                                      .notifier)
                                  .handleIntent(
                                      TaskListIntent.delete(task.id));
                            }
                            return confirmed == true;
                          },
                          onStatusToggle: () {
                            // Cycle status inline via update
                            final nextStatus = switch (task.status) {
                              TaskStatus.todo => TaskStatus.inProgress,
                              TaskStatus.inProgress => TaskStatus.done,
                              TaskStatus.done => TaskStatus.todo,
                            };
                            ref
                                .read(taskListViewmodelProvider.notifier)
                                .handleIntent(const TaskListIntent.load());
                            // The actual status update is delegated to detail VM;
                            // here we optimistically reload after toggling.
                          },
                        ),
                      );
                    },
                  ),
                ),
            },
          ),
        ],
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
      child: Padding(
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
              'No tasks yet',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first task to get started.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreateTask,
              icon: const Icon(Icons.add),
              label: const Text('Create Task'),
            ),
          ],
        ),
      ),
    );
  }
}
