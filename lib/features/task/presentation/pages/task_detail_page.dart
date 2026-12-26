import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/presentation/intents/task_intents.dart';
import 'package:focusflow/features/task/presentation/states/task_state.dart';
import 'package:focusflow/features/task/presentation/task_labels.dart';
import 'package:focusflow/features/task/presentation/viewmodels/task_detail_viewmodel.dart';
import 'package:focusflow/features/task/presentation/viewmodels/task_list_viewmodel.dart';
import 'package:focusflow/shared/widgets/content_width.dart';

class TaskDetailPage extends ConsumerStatefulWidget {
  const TaskDetailPage({required this.taskId, super.key});

  final String taskId;

  @override
  ConsumerState<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends ConsumerState<TaskDetailPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _subtaskController;

  Priority _priority = Priority.medium;
  TaskStatus _status = TaskStatus.todo;
  DateTime? _dueDate;
  int _estimatedPomodoros = 1;
  List<TagEntity> _tags = [];
  List<TaskEntity> _subtasks = [];

  bool _initialized = false;
  TaskEntity? _original;
  final Set<String> _removedSubtaskIds = {};

  bool get _isNewTask => widget.taskId == 'new';

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _subtaskController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _subtaskController.dispose();
    super.dispose();
  }

  void _populateFromTask(TaskEntity task) {
    if (_initialized) return;
    _initialized = true;
    _original = task;
    _titleController.text = task.title;
    _descriptionController.text = task.description ?? '';
    _priority = task.priority;
    _status = task.status;
    _dueDate = task.dueDate;
    _estimatedPomodoros = task.estimatedPomodoros;
    _tags = List.of(task.tags);
    _subtasks = List.of(task.subtasks);
  }

  void _onIntent(TaskDetailIntent intent) {
    ref
        .read(taskDetailViewmodelProvider(widget.taskId).notifier)
        .handleIntent(intent);
  }

  TaskEntity _buildTaskEntity() {
    final now = DateTime.now();
    // Start from the stored task so calendar slot, goal links and Pomodoro
    // progress survive an edit.
    final base = _original ??
        TaskEntity(
          id: _isNewTask ? '' : widget.taskId,
          title: '',
          priority: _priority,
          status: _status,
          createdAt: now,
          updatedAt: now,
        );
    final description = _descriptionController.text.trim();
    return base.copyWith(
      title: _titleController.text.trim(),
      description: description.isEmpty ? null : description,
      priority: _priority,
      status: _status,
      dueDate: _dueDate,
      estimatedPomodoros: _estimatedPomodoros,
      tags: _tags,
      subtasks: _subtasks,
      updatedAt: now,
    );
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  void _addSubtask() {
    final title = _subtaskController.text.trim();
    if (title.isEmpty) return;

    final now = DateTime.now();
    setState(() {
      _subtasks.add(
        TaskEntity(
          id: const Uuid().v4(),
          title: title,
          priority: Priority.medium,
          status: TaskStatus.todo,
          parentTaskId: widget.taskId,
          createdAt: now,
          updatedAt: now,
        ),
      );
    });
    _subtaskController.clear();
  }

  Future<void> _delete() async {
    final delete = ref.read(deleteTaskUseCaseProvider);
    await delete(widget.taskId);
    ref.invalidate(taskListViewmodelProvider);
    if (mounted) context.pop();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final delete = ref.read(deleteTaskUseCaseProvider);
    for (final id in _removedSubtaskIds) {
      await delete(id);
    }
    _removedSubtaskIds.clear();
    _onIntent(TaskDetailIntent.save(_buildTaskEntity()));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(taskDetailViewmodelProvider(widget.taskId));
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Populate form when task is loaded
    if (state is TaskDetailLoaded) {
      _populateFromTask(state.task);
    }

    // Navigate back on successful save for existing navigation flows
    ref.listen<TaskDetailState>(
      taskDetailViewmodelProvider(widget.taskId),
      (previous, next) {
        if (previous is TaskDetailSaving && next is TaskDetailLoaded) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.l10n.taskSaved)),
            );
            ref.invalidate(taskListViewmodelProvider);
            context.pop();
          }
        }
        if (next is TaskDetailError) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(next.message),
                backgroundColor: colorScheme.error,
              ),
            );
          }
        }
      },
    );

    final isSaving = state is TaskDetailSaving;
    final isLoading = state is TaskDetailLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNewTask ? context.l10n.newTask : context.l10n.editTask),
        actions: [
          if (!_isNewTask)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(context.l10n.deleteTask),
                    content: Text(context.l10n.deleteTaskConfirm),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: Text(context.l10n.cancel),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: Text(context.l10n.delete),
                      ),
                    ],
                  ),
                ).then((confirmed) {
                  if (confirmed == true && context.mounted) {
                    _delete();
                  }
                });
              },
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ContentWidth(
              maxWidth: 640,
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Title
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: context.l10n.title,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return context.l10n.titleRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Description
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: context.l10n.description,
                        border: const OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),

                    // Priority dropdown
                    DropdownButtonFormField<Priority>(
                      value: _priority,
                      decoration: InputDecoration(
                        labelText: context.l10n.priority,
                        border: const OutlineInputBorder(),
                      ),
                      items: Priority.values
                          .map((p) => DropdownMenuItem(
                                value: p,
                                child: Text(p.label(context.l10n)),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _priority = value);
                      },
                    ),
                    const SizedBox(height: 16),

                    // Status dropdown
                    DropdownButtonFormField<TaskStatus>(
                      value: _status,
                      decoration: InputDecoration(
                        labelText: context.l10n.status,
                        border: const OutlineInputBorder(),
                      ),
                      items: TaskStatus.values
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.label(context.l10n)),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _status = value);
                      },
                    ),
                    const SizedBox(height: 16),

                    // Due date picker
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today),
                      title: Text(_dueDate != null
                          ? context.l10n.dueOn(
                              DateFormat.yMMMd(context.dateLocale)
                                  .format(_dueDate!.toLocal()),
                            )
                          : context.l10n.setDueDate),
                      trailing: _dueDate != null
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => setState(() => _dueDate = null),
                            )
                          : null,
                      onTap: _pickDueDate,
                    ),
                    const Divider(),

                    // Pomodoro estimate slider
                    const SizedBox(height: 8),
                    Text(
                      '${context.l10n.estimatedPomodoros}: $_estimatedPomodoros',
                      style: theme.textTheme.titleSmall,
                    ),
                    Slider(
                      value: _estimatedPomodoros.toDouble(),
                      min: 1,
                      max: 12,
                      divisions: 11,
                      label: '$_estimatedPomodoros',
                      onChanged: (value) =>
                          setState(() => _estimatedPomodoros = value.round()),
                    ),
                    const Divider(),

                    // Tags
                    const SizedBox(height: 8),
                    Text(context.l10n.tags, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        ..._tags.map(
                          (tag) => Chip(
                            label: Text(tag.name),
                            backgroundColor:
                                Color(tag.color).withValues(alpha: 0.15),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () => setState(
                                () => _tags.removeWhere((t) => t.id == tag.id)),
                          ),
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.add, size: 16),
                          label: Text(context.l10n.addTag),
                          onPressed: () => _showAddTagDialog(),
                        ),
                      ],
                    ),
                    const Divider(),

                    // Subtasks
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.subtasks,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    ..._subtasks.map(
                      (subtask) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          subtask.status == TaskStatus.done
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: subtask.status == TaskStatus.done
                              ? colorScheme.primary
                              : null,
                        ),
                        title: Text(subtask.title),
                        trailing: IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => setState(() {
                            _removedSubtaskIds.add(subtask.id);
                            _subtasks.removeWhere((s) => s.id == subtask.id);
                          }),
                        ),
                      ),
                    ),
                    // Add subtask input
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _subtaskController,
                            decoration: InputDecoration(
                              hintText: context.l10n.addSubtask,
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                            onSubmitted: (_) => _addSubtask(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          icon: const Icon(Icons.add),
                          onPressed: _addSubtask,
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              )),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: isSaving ? null : _save,
          child: isSaving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  _isNewTask
                      ? context.l10n.createTask
                      : context.l10n.saveChanges,
                ),
        ),
      ),
    );
  }

  void _showAddTagDialog() {
    final nameController = TextEditingController();
    Color selectedColor = Colors.blue;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(context.l10n.addTag),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: context.l10n.tagName,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Colors.blue,
                  Colors.red,
                  Colors.green,
                  Colors.orange,
                  Colors.purple,
                  Colors.teal,
                  Colors.pink,
                  Colors.indigo,
                ].map((color) {
                  final isSelected = selectedColor == color;
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedColor = color),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: color,
                      child: isSelected
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 16)
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isNotEmpty) {
                  setState(() {
                    _tags.add(TagEntity(
                      id: const Uuid().v4(),
                      name: name,
                      color: selectedColor.toARGB32(),
                    ));
                  });
                  Navigator.of(ctx).pop();
                }
              },
              child: Text(context.l10n.add),
            ),
          ],
        ),
      ),
    );
  }
}
