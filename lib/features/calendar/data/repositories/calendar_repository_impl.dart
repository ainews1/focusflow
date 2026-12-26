import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import 'package:focusflow/core/database/app_database.dart';
import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/core/utils/typedefs.dart';
import 'package:focusflow/features/calendar/domain/entities/calendar_entity.dart';
import 'package:focusflow/features/calendar/domain/repositories/calendar_repository.dart';
import 'package:focusflow/features/task/data/datasources/task_local_datasource.dart';

const _uuid = Uuid();

/// Calendar repository backed by the tasks table.
///
/// Time blocks are derived from tasks that have [scheduledStart] and
/// [scheduledEnd] set. The task's id is reused as the time block id so that
/// updates and deletes map 1-to-1.
@Injectable(as: CalendarRepository)
class CalendarRepositoryImpl implements CalendarRepository {
  CalendarRepositoryImpl({required this.taskDao});

  final TaskDao taskDao;

  // ---------------------------------------------------------------------------
  // Reads
  // ---------------------------------------------------------------------------

  @override
  ResultFuture<List<TimeBlock>> getTimeBlocksForDate(DateTime date) async {
    try {
      final start = DateTime(date.year, date.month, date.day);
      final end = start.add(const Duration(days: 1));
      final tasks = await taskDao.getScheduledTasks();
      final blocks = tasks
          .where((t) =>
              t.scheduledStart != null &&
              t.scheduledEnd != null &&
              t.scheduledStart!.isBefore(end) &&
              t.scheduledEnd!.isAfter(start))
          .map(_taskDataToTimeBlock)
          .toList();
      return Right(blocks);
    } catch (e) {
      return Left(
        Failure.database(message: 'Failed to get time blocks for date: $e'),
      );
    }
  }

  @override
  ResultFuture<List<TimeBlock>> getTimeBlocksForRange(
    DateTime start,
    DateTime end,
  ) async {
    try {
      final tasks = await taskDao.getScheduledTasks();
      final blocks = tasks
          .where((t) =>
              t.scheduledStart != null &&
              t.scheduledEnd != null &&
              t.scheduledStart!.isBefore(end) &&
              t.scheduledEnd!.isAfter(start))
          .map(_taskDataToTimeBlock)
          .toList();
      return Right(blocks);
    } catch (e) {
      return Left(
        Failure.database(
          message: 'Failed to get time blocks for range: $e',
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Writes
  // ---------------------------------------------------------------------------

  @override
  ResultFuture<TimeBlock> createTimeBlock(TimeBlock block) async {
    try {
      // If this time block is linked to an existing task, update that task's
      // scheduled times. Otherwise create a lightweight placeholder task.
      if (block.taskId != null) {
        final existing = await taskDao.getTaskById(block.taskId!);
        if (existing != null) {
          await taskDao.updateTask(
            TasksTableCompanion(
              id: Value(existing.id),
              title: Value(existing.title),
              scheduledStart: Value(block.startTime),
              scheduledEnd: Value(block.endTime),
              updatedAt: Value(DateTime.now()),
            ),
          );
          return Right(block);
        }
      }

      // No linked task — create a new task entry to back this time block.
      final id = block.id.isEmpty ? _uuid.v4() : block.id;
      await taskDao.insertTask(
        TasksTableCompanion.insert(
          id: id,
          title: block.title,
          scheduledStart: Value(block.startTime),
          scheduledEnd: Value(block.endTime),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      return Right(block.copyWith(id: id, taskId: id));
    } catch (e) {
      return Left(
        Failure.database(message: 'Failed to create time block: $e'),
      );
    }
  }

  @override
  ResultFuture<TimeBlock> updateTimeBlock(TimeBlock block) async {
    try {
      final taskId = block.taskId ?? block.id;
      final existing = await taskDao.getTaskById(taskId);
      if (existing == null) {
        return Left(Failure.notFound(entity: 'TimeBlock', id: taskId));
      }

      await taskDao.updateTask(
        TasksTableCompanion(
          id: Value(existing.id),
          title: Value(block.title),
          scheduledStart: Value(block.startTime),
          scheduledEnd: Value(block.endTime),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return Right(block);
    } catch (e) {
      return Left(
        Failure.database(message: 'Failed to update time block: $e'),
      );
    }
  }

  @override
  ResultVoid deleteTimeBlock(String id) async {
    try {
      // The time block id corresponds to the task id.
      await taskDao.deleteTask(id);
      return const Right(null);
    } catch (e) {
      return Left(
        Failure.database(message: 'Failed to delete time block: $e'),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Mappers
  // ---------------------------------------------------------------------------

  // Matches AppColors priority colours: low, medium, high, critical.
  static const _priorityColors = [
    0xFF7C84A0,
    0xFF5AA9FF,
    0xFFFFB454,
    0xFFFF6B6B,
  ];

  static TimeBlock _taskDataToTimeBlock(TasksTableData data) {
    return TimeBlock(
      id: data.id,
      taskId: data.id,
      title: data.title,
      startTime: data.scheduledStart!,
      endTime: data.scheduledEnd!,
      color: _priorityColors[data.priority.clamp(0, 3)],
    );
  }
}
