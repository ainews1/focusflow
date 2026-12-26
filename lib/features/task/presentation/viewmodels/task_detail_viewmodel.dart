import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/domain/repositories/task_repository.dart';
import 'package:focusflow/features/task/domain/usecases/task_usecases.dart';
import 'package:focusflow/features/task/presentation/intents/task_intents.dart';
import 'package:focusflow/features/task/presentation/states/task_state.dart';

part 'task_detail_viewmodel.g.dart';

@Riverpod(
    dependencies: [getTaskByIdUseCase, updateTaskUseCase, createTaskUseCase])
class TaskDetailViewmodel extends _$TaskDetailViewmodel {
  late final GetTaskByIdUseCase _getTaskById;
  late final UpdateTaskUseCase _updateTask;
  late final CreateTaskUseCase _createTask;

  @override
  TaskDetailState build(String taskId) {
    _getTaskById = ref.watch(getTaskByIdUseCaseProvider);
    _updateTask = ref.watch(updateTaskUseCaseProvider);
    _createTask = ref.watch(createTaskUseCaseProvider);

    if (taskId != 'new') {
      _loadTask(taskId);
    }
    return const TaskDetailState.initial();
  }

  Future<void> handleIntent(TaskDetailIntent intent) async {
    switch (intent) {
      case LoadTaskDetailIntent(:final id):
        await _loadTask(id);
      case SaveTaskIntent(:final task):
        await _saveTask(task);
      case ToggleStatusIntent():
        await _toggleStatus();
      case AddSubtaskIntent(:final title):
        _addSubtask(title);
    }
  }

  Future<void> _loadTask(String id) async {
    state = const TaskDetailState.loading();
    final result = await _getTaskById(id);
    result.fold(
      (failure) => state = TaskDetailState.error(message: failure.toString()),
      (task) => state = TaskDetailState.loaded(task: task),
    );
  }

  Future<void> _saveTask(TaskEntity task) async {
    state = const TaskDetailState.saving();
    final isNew = task.id.isEmpty || task.id == 'new';
    final taskToSave = isNew
        ? task.copyWith(
            id: const Uuid().v4(),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          )
        : task.copyWith(updatedAt: DateTime.now());

    final result =
        isNew ? await _createTask(taskToSave) : await _updateTask(taskToSave);
    result.fold(
      (failure) => state = TaskDetailState.error(message: failure.toString()),
      (saved) => state = TaskDetailState.loaded(task: saved),
    );
  }

  Future<void> _toggleStatus() async {
    final current = state;
    if (current is! TaskDetailLoaded) return;

    final task = current.task;
    final nextStatus = switch (task.status) {
      TaskStatus.todo => TaskStatus.inProgress,
      TaskStatus.inProgress => TaskStatus.done,
      TaskStatus.done => TaskStatus.todo,
    };

    await _saveTask(task.copyWith(status: nextStatus));
  }

  void _addSubtask(String title) {
    final current = state;
    if (current is! TaskDetailLoaded) return;

    final now = DateTime.now();
    final subtask = TaskEntity(
      id: const Uuid().v4(),
      title: title,
      priority: Priority.medium,
      status: TaskStatus.todo,
      parentTaskId: current.task.id,
      createdAt: now,
      updatedAt: now,
    );

    state = TaskDetailState.loaded(
      task: current.task.copyWith(
        subtasks: [...current.task.subtasks, subtask],
      ),
    );
  }
}

// -- Provider implementations that bridge GetIt → Riverpod --

@riverpod
GetTaskByIdUseCase getTaskByIdUseCase(Ref ref) =>
    GetTaskByIdUseCase(getIt<TaskRepository>());

@riverpod
UpdateTaskUseCase updateTaskUseCase(Ref ref) =>
    UpdateTaskUseCase(getIt<TaskRepository>());

@riverpod
CreateTaskUseCase createTaskUseCase(Ref ref) =>
    CreateTaskUseCase(getIt<TaskRepository>());
