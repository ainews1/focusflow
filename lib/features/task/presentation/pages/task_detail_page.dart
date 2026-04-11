import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/presentation/intents/task_intents.dart';
import 'package:focusflow/features/task/presentation/states/task_state.dart';
import 'package:focusflow/features/task/presentation/viewmodels/task_detail_viewmodel.dart';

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
    return TaskEntity(
      id: _isNewTask ? '' : widget.taskId,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      priority: _priority,
      status: _status,
      dueDate: _dueDate,
      estimatedPomodoros: _estimatedPomodoros,
      tags: _tags,
      subtasks: _subtasks,
      createdAt: now,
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

  void _save() {
    if (!_formKey.currentState!.validate()) return;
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
              const SnackBar(content: Text('Task saved')),
            );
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
        title: Text(_isNewTask ? 'New Task' : 'Edit Task'),
        actions: [
          if (!_isNewTask)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Task'),
                    content: const Text(
                        'Are you sure you want to delete this task?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                ).then((confirmed) {
                  if (confirmed == true && context.mounted) {
                    context.pop();
                  }
                });
              },
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Title
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Title is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Description
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),

                  // Priority dropdown
                  DropdownButtonFormField<Priority>(
                    value: _priority,
                    decoration: const InputDecoration(
                      labelText: 'Priority',
                      border: OutlineInputBorder(),
                    ),
                    items: Priority.values
                        .map((p) => DropdownMenuItem(
                              value: p,
                              child: Text(p.name[0].toUpperCase() +
                                  p.name.substring(1)),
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
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                    items: TaskStatus.values
                        .map((s) => DropdownMenuItem(
                              value: s,
                              child: Text(switch (s) {
                                TaskStatus.todo => 'To Do',
                                TaskStatus.inProgress => 'In Progress',
                                TaskStatus.done => 'Done',
                              }),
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
                        ? 'Due: ${_dueDate!.toLocal().toString().split(' ')[0]}'
                        : 'Set due date'),
                    trailing: _dueDate != null
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () =>
                                setState(() => _dueDate = null),
                          )
                        : null,
                    onTap: _pickDueDate,
                  ),
                  const Divider(),

                  // Pomodoro estimate slider
                  const SizedBox(height: 8),
                  Text(
                    'Estimated Pomodoros: $_estimatedPomodoros',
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
                  Text('Tags', style: theme.textTheme.titleSmall),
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
                        label: const Text('Add Tag'),
                        onPressed: () => _showAddTagDialog(),
                      ),
                    ],
                  ),
                  const Divider(),

                  // Subtasks
                  const SizedBox(height: 8),
                  Text('Subtasks', style: theme.textTheme.titleSmall),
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
                        onPressed: () => setState(() =>
                            _subtasks.removeWhere((s) => s.id == subtask.id)),
                      ),
                    ),
                  ),
                  // Add subtask input
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _subtaskController,
                          decoration: const InputDecoration(
                            hintText: 'Add a subtask...',
                            border: OutlineInputBorder(),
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
            ),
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
              : Text(_isNewTask ? 'Create Task' : 'Save Changes'),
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
          title: const Text('Add Tag'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Tag name',
                  border: OutlineInputBorder(),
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
                    onTap: () =>
                        setDialogState(() => selectedColor = color),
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
              child: const Text('Cancel'),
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
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
