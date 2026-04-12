import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_entity.freezed.dart';
part 'task_entity.g.dart';

enum Priority { low, medium, high, critical }

enum TaskStatus { todo, inProgress, done }

@freezed
abstract class TagEntity with _$TagEntity {
  const factory TagEntity({
    required String id,
    required String name,
    required int color,
  }) = _TagEntity;

  factory TagEntity.fromJson(Map<String, dynamic> json) =>
      _$TagEntityFromJson(json);
}

@freezed
abstract class TaskEntity with _$TaskEntity {
  const factory TaskEntity({
    required String id,
    required String title,
    String? description,
    required Priority priority,
    required TaskStatus status,
    DateTime? dueDate,
    DateTime? scheduledStart,
    DateTime? scheduledEnd,
    @Default(1) int estimatedPomodoros,
    @Default(0) int completedPomodoros,
    @Default(false) bool isRecurring,
    String? recurringRule,
    String? parentTaskId,
    @Default(false) bool isGoal,
    @Default([]) List<TagEntity> tags,
    @Default([]) List<TaskEntity> subtasks,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _TaskEntity;

  factory TaskEntity.fromJson(Map<String, dynamic> json) =>
      _$TaskEntityFromJson(json);
}
