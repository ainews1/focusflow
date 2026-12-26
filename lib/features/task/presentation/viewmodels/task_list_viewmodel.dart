import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/domain/repositories/task_repository.dart';
import 'package:focusflow/features/task/domain/usecases/task_usecases.dart';
import 'package:focusflow/features/task/presentation/intents/task_intents.dart';
import 'package:focusflow/features/task/presentation/states/task_state.dart';
import 'package:focusflow/features/task/presentation/viewmodels/task_detail_viewmodel.dart'
    show updateTaskUseCaseProvider;

part 'task_list_viewmodel.g.dart';

@Riverpod(
    dependencies: [getAllTasksUseCase, deleteTaskUseCase, searchTasksUseCase])
class TaskListViewmodel extends _$TaskListViewmodel {
  late final GetAllTasksUseCase _getAllTasks;
  late final DeleteTaskUseCase _deleteTask;
  late final SearchTasksUseCase _searchTasks;

  @override
  TaskListState build() {
    _getAllTasks = ref.watch(getAllTasksUseCaseProvider);
    _deleteTask = ref.watch(deleteTaskUseCaseProvider);
    _searchTasks = ref.watch(searchTasksUseCaseProvider);

    _loadTasks();
    return const TaskListState.initial();
  }

  Future<void> handleIntent(TaskListIntent intent) async {
    switch (intent) {
      case LoadTasksIntent():
        await _loadTasks();
      case RefreshTasksIntent():
        await _loadTasks();
      case FilterTasksIntent(:final status):
        await _filterTasks(status);
      case SearchTasksIntent(:final query):
        await _searchTasksByQuery(query);
      case DeleteTaskIntent(:final id):
        await _deleteTaskById(id);
    }
  }

  /// Cycle todo → in progress → done → todo.
  Future<void> toggleStatus(TaskEntity task) async {
    final next = switch (task.status) {
      TaskStatus.todo => TaskStatus.inProgress,
      TaskStatus.inProgress => TaskStatus.done,
      TaskStatus.done => TaskStatus.todo,
    };
    final filter = switch (state) {
      TaskListLoaded(:final filter) => filter,
      _ => null,
    };
    final update = ref.read(updateTaskUseCaseProvider);
    await update(task.copyWith(status: next, updatedAt: DateTime.now()));
    // Reload in place: no spinner flash, and the filter stays applied.
    final result = await _getAllTasks();
    result.fold(
      (failure) => state = TaskListState.error(message: failure.toString()),
      (tasks) => state = TaskListState.loaded(
        tasks: filter == null
            ? tasks
            : tasks.where((t) => t.status == filter).toList(),
        filter: filter,
      ),
    );
  }

  Future<void> _loadTasks() async {
    state = const TaskListState.loading();
    final result = await _getAllTasks();
    result.fold(
      (failure) => state = TaskListState.error(message: failure.toString()),
      (tasks) => state = TaskListState.loaded(tasks: tasks),
    );
  }

  Future<void> _filterTasks(TaskStatus? status) async {
    state = const TaskListState.loading();
    final result = await _getAllTasks();
    result.fold(
      (failure) => state = TaskListState.error(message: failure.toString()),
      (tasks) {
        final filtered = status == null
            ? tasks
            : tasks.where((t) => t.status == status).toList();
        state = TaskListState.loaded(tasks: filtered, filter: status);
      },
    );
  }

  Future<void> _searchTasksByQuery(String query) async {
    if (query.isEmpty) {
      await _loadTasks();
      return;
    }
    state = const TaskListState.loading();
    final result = await _searchTasks(query);
    result.fold(
      (failure) => state = TaskListState.error(message: failure.toString()),
      (tasks) => state = TaskListState.loaded(tasks: tasks),
    );
  }

  Future<void> _deleteTaskById(String id) async {
    final deleteResult = await _deleteTask(id);
    final deleteError = deleteResult.fold((f) => f, (_) => null);
    if (deleteError != null) {
      state = TaskListState.error(message: deleteError.toString());
      return;
    }
    final reloadResult = await _getAllTasks();
    reloadResult.fold(
      (failure) => state = TaskListState.error(message: failure.toString()),
      (tasks) => state = TaskListState.loaded(tasks: tasks),
    );
  }
}

// -- Provider implementations that bridge GetIt → Riverpod --

@riverpod
GetAllTasksUseCase getAllTasksUseCase(Ref ref) =>
    GetAllTasksUseCase(getIt<TaskRepository>());

@riverpod
DeleteTaskUseCase deleteTaskUseCase(Ref ref) =>
    DeleteTaskUseCase(getIt<TaskRepository>());

@riverpod
SearchTasksUseCase searchTasksUseCase(Ref ref) =>
    SearchTasksUseCase(getIt<TaskRepository>());
