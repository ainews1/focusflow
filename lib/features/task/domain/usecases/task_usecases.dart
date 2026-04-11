import 'package:focusflow/core/utils/typedefs.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/domain/repositories/task_repository.dart';

class GetAllTasksUseCase {
  const GetAllTasksUseCase(this._repository);
  final TaskRepository _repository;

  ResultFuture<List<TaskEntity>> call() => _repository.getAllTasks();
}

class GetTaskByIdUseCase {
  const GetTaskByIdUseCase(this._repository);
  final TaskRepository _repository;

  ResultFuture<TaskEntity> call(String id) => _repository.getTaskById(id);
}

class CreateTaskUseCase {
  const CreateTaskUseCase(this._repository);
  final TaskRepository _repository;

  ResultFuture<TaskEntity> call(TaskEntity task) =>
      _repository.createTask(task);
}

class UpdateTaskUseCase {
  const UpdateTaskUseCase(this._repository);
  final TaskRepository _repository;

  ResultFuture<TaskEntity> call(TaskEntity task) =>
      _repository.updateTask(task);
}

class DeleteTaskUseCase {
  const DeleteTaskUseCase(this._repository);
  final TaskRepository _repository;

  ResultVoid call(String id) => _repository.deleteTask(id);
}

class SearchTasksUseCase {
  const SearchTasksUseCase(this._repository);
  final TaskRepository _repository;

  ResultFuture<List<TaskEntity>> call(String query) =>
      _repository.searchTasks(query);
}
