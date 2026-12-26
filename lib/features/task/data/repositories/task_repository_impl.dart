import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:focusflow/core/database/app_database.dart';
import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/core/utils/typedefs.dart';
import 'package:focusflow/features/task/data/datasources/task_local_datasource.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/domain/repositories/task_repository.dart';

@Injectable(as: TaskRepository)
class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl({required this.taskDao});

  final TaskDao taskDao;

  // ---------------------------------------------------------------------------
  // Reads
  // ---------------------------------------------------------------------------

  @override
  ResultFuture<List<TaskEntity>> getAllTasks() async {
    try {
      final tasksWithTags = await taskDao.getTasksWithTags();
      final entities = tasksWithTags.entries.map((entry) {
        final tags = entry.value.map(_tagDataToEntity).toList();
        return _taskDataToEntity(entry.key, tags: tags);
      }).toList();
      return Right(entities);
    } catch (e) {
      return Left(
        Failure.database(message: 'Failed to get all tasks: $e'),
      );
    }
  }

  @override
  ResultFuture<TaskEntity> getTaskById(String id) async {
    try {
      final data = await taskDao.getTaskById(id);
      if (data == null) {
        return Left(Failure.notFound(entity: 'Task', id: id));
      }
      final tags = await taskDao.getTagsForTask(id);
      final children = await _mapTaskRowsWithTags(
        await taskDao.getChildTasks(id),
      );
      return Right(
        _taskDataToEntity(data, tags: tags.map(_tagDataToEntity).toList())
            .copyWith(subtasks: children),
      );
    } catch (e) {
      return Left(
        Failure.database(message: 'Failed to get task by id: $e'),
      );
    }
  }

  @override
  ResultFuture<List<TaskEntity>> getTasksByDate(DateTime date) async {
    try {
      final rows = await taskDao.getTasksByDate(date);
      final entities = await _mapTaskRowsWithTags(rows);
      return Right(entities);
    } catch (e) {
      return Left(
        Failure.database(message: 'Failed to get tasks by date: $e'),
      );
    }
  }

  @override
  ResultFuture<List<TaskEntity>> getTasksByStatus(TaskStatus status) async {
    try {
      final rows = await taskDao.getTasksByStatus(status.index);
      final entities = await _mapTaskRowsWithTags(rows);
      return Right(entities);
    } catch (e) {
      return Left(
        Failure.database(message: 'Failed to get tasks by status: $e'),
      );
    }
  }

  @override
  ResultFuture<List<TaskEntity>> searchTasks(String query) async {
    try {
      final rows = await taskDao.searchTasks(query);
      final entities = await _mapTaskRowsWithTags(rows);
      return Right(entities);
    } catch (e) {
      return Left(
        Failure.database(message: 'Failed to search tasks: $e'),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Writes
  // ---------------------------------------------------------------------------

  @override
  ResultFuture<TaskEntity> createTask(TaskEntity task) async {
    try {
      final companion = _entityToCompanion(task);
      await taskDao.insertTask(companion);

      // Persist tags: ensure each tag exists, then link.
      for (final tag in task.tags) {
        await _ensureTagExists(tag);
        await taskDao.addTagToTask(task.id, tag.id);
      }
      await _saveSubtasks(task);

      return Right(task);
    } catch (e) {
      return Left(
        Failure.database(message: 'Failed to create task: $e'),
      );
    }
  }

  @override
  ResultFuture<TaskEntity> updateTask(TaskEntity task) async {
    try {
      final companion = _entityToCompanion(task);
      await taskDao.updateTask(companion);

      // Reconcile tags: remove old links, add new ones.
      final existingTags = await taskDao.getTagsForTask(task.id);
      final existingTagIds = existingTags.map((t) => t.id).toSet();
      final newTagIds = task.tags.map((t) => t.id).toSet();

      for (final oldId in existingTagIds.difference(newTagIds)) {
        await taskDao.removeTagFromTask(task.id, oldId);
      }
      for (final tag in task.tags) {
        if (!existingTagIds.contains(tag.id)) {
          await _ensureTagExists(tag);
          await taskDao.addTagToTask(task.id, tag.id);
        }
      }
      await _saveSubtasks(task);

      return Right(task);
    } catch (e) {
      return Left(
        Failure.database(message: 'Failed to update task: $e'),
      );
    }
  }

  @override
  ResultVoid deleteTask(String id) async {
    try {
      await taskDao.deleteTask(id);
      return const Right(null);
    } catch (e) {
      return Left(
        Failure.database(message: 'Failed to delete task: $e'),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Goals & Hierarchy
  // ---------------------------------------------------------------------------

  @override
  ResultFuture<List<TaskEntity>> getAllGoals() async {
    try {
      final rows = await taskDao.getAllGoals();
      final entities = await _mapTaskRowsWithTags(rows);
      return Right(entities);
    } catch (e) {
      return Left(
        Failure.database(message: 'Failed to get all goals: $e'),
      );
    }
  }

  @override
  ResultFuture<List<TaskEntity>> getChildTasks(String parentId) async {
    try {
      final rows = await taskDao.getChildTasks(parentId);
      final entities = await _mapTaskRowsWithTags(rows);
      return Right(entities);
    } catch (e) {
      return Left(
        Failure.database(message: 'Failed to get child tasks: $e'),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Streams
  // ---------------------------------------------------------------------------

  @override
  Stream<List<TaskEntity>> watchAllTasks() {
    return taskDao.watchTasksWithTags().map((tasksWithTags) {
      return tasksWithTags.entries.map((entry) {
        final tags = entry.value.map(_tagDataToEntity).toList();
        return _taskDataToEntity(entry.key, tags: tags);
      }).toList();
    });
  }

  @override
  Stream<List<TaskEntity>> watchAllGoals() {
    return taskDao.watchAllGoals().asyncMap((goals) async {
      return _mapTaskRowsWithTags(goals);
    });
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<List<TaskEntity>> _mapTaskRowsWithTags(
    List<TasksTableData> rows,
  ) async {
    final entities = <TaskEntity>[];
    for (final row in rows) {
      final tags = await taskDao.getTagsForTask(row.id);
      entities.add(
        _taskDataToEntity(row, tags: tags.map(_tagDataToEntity).toList()),
      );
    }
    return entities;
  }

  // Adds or updates only. Removing a subtask is an explicit deleteTask, so a
  // caller holding a task without its subtasks can never wipe them.
  Future<void> _saveSubtasks(TaskEntity task) async {
    for (final subtask in task.subtasks) {
      final companion = _entityToCompanion(
        subtask.copyWith(parentTaskId: task.id),
      );
      if (await taskDao.getTaskById(subtask.id) == null) {
        await taskDao.insertTask(companion);
      } else {
        await taskDao.updateTask(companion);
      }
    }
  }

  Future<void> _ensureTagExists(TagEntity tag) async {
    try {
      await taskDao.insertTag(
        TagsTableCompanion.insert(
          id: tag.id,
          name: tag.name,
          color: tag.color,
        ),
      );
    } catch (_) {
      // Tag already exists — ignore unique constraint violation.
    }
  }

  // ---------------------------------------------------------------------------
  // Mappers
  // ---------------------------------------------------------------------------

  static TaskEntity _taskDataToEntity(
    TasksTableData data, {
    List<TagEntity> tags = const [],
  }) {
    return TaskEntity(
      id: data.id,
      title: data.title,
      description: data.description,
      priority: Priority.values[data.priority],
      status: TaskStatus.values[data.status],
      dueDate: data.dueDate,
      scheduledStart: data.scheduledStart,
      scheduledEnd: data.scheduledEnd,
      estimatedPomodoros: data.estimatedPomodoros,
      completedPomodoros: data.completedPomodoros,
      isRecurring: data.isRecurring,
      recurringRule: data.recurringRule,
      parentTaskId: data.parentTaskId,
      isGoal: data.isGoal,
      tags: tags,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
    );
  }

  static TagEntity _tagDataToEntity(TagsTableData data) {
    return TagEntity(
      id: data.id,
      name: data.name,
      color: data.color,
    );
  }

  static TasksTableCompanion _entityToCompanion(TaskEntity entity) {
    return TasksTableCompanion(
      id: Value(entity.id),
      title: Value(entity.title),
      description: Value(entity.description),
      priority: Value(entity.priority.index),
      status: Value(entity.status.index),
      dueDate: Value(entity.dueDate),
      scheduledStart: Value(entity.scheduledStart),
      scheduledEnd: Value(entity.scheduledEnd),
      estimatedPomodoros: Value(entity.estimatedPomodoros),
      completedPomodoros: Value(entity.completedPomodoros),
      isRecurring: Value(entity.isRecurring),
      recurringRule: Value(entity.recurringRule),
      parentTaskId: Value(entity.parentTaskId),
      isGoal: Value(entity.isGoal),
      createdAt: Value(entity.createdAt),
      updatedAt: Value(entity.updatedAt),
    );
  }
}
