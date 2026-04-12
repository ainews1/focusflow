import 'package:focusflow/core/utils/typedefs.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';

abstract interface class TaskRepository {
  ResultFuture<List<TaskEntity>> getAllTasks();

  ResultFuture<TaskEntity> getTaskById(String id);

  ResultFuture<List<TaskEntity>> getTasksByDate(DateTime date);

  ResultFuture<List<TaskEntity>> getTasksByStatus(TaskStatus status);

  ResultFuture<TaskEntity> createTask(TaskEntity task);

  ResultFuture<TaskEntity> updateTask(TaskEntity task);

  ResultVoid deleteTask(String id);

  ResultFuture<List<TaskEntity>> searchTasks(String query);

  ResultFuture<List<TaskEntity>> getAllGoals();

  ResultFuture<List<TaskEntity>> getChildTasks(String parentId);

  Stream<List<TaskEntity>> watchAllTasks();

  Stream<List<TaskEntity>> watchAllGoals();
}
