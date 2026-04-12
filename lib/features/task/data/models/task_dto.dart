import 'package:json_annotation/json_annotation.dart';

import 'package:focusflow/features/task/domain/entities/task_entity.dart';

part 'task_dto.g.dart';

// ---------------------------------------------------------------------------
// TagDto
// ---------------------------------------------------------------------------

@JsonSerializable()
class TagDto {
  final String id;
  final String name;
  final int color;

  const TagDto({
    required this.id,
    required this.name,
    required this.color,
  });

  factory TagDto.fromJson(Map<String, dynamic> json) => _$TagDtoFromJson(json);
  Map<String, dynamic> toJson() => _$TagDtoToJson(this);

  TagEntity toEntity() => TagEntity(
        id: id,
        name: name,
        color: color,
      );

  static TagDto fromEntity(TagEntity entity) => TagDto(
        id: entity.id,
        name: entity.name,
        color: entity.color,
      );
}

// ---------------------------------------------------------------------------
// TaskDto
// ---------------------------------------------------------------------------

@JsonSerializable()
class TaskDto {
  final String id;
  final String title;
  final String? description;

  /// Stored as int: 0=low, 1=medium, 2=high, 3=critical
  final int priority;

  /// Stored as int: 0=todo, 1=inProgress, 2=done
  final int status;

  /// ISO 8601 string for JSON; nullable.
  final String? dueDate;
  final String? scheduledStart;
  final String? scheduledEnd;

  final int estimatedPomodoros;
  final int completedPomodoros;
  final bool isRecurring;
  final String? recurringRule;
  final String? parentTaskId;
  final bool isGoal;
  final List<TagDto> tags;

  /// ISO 8601 strings.
  final String createdAt;
  final String updatedAt;

  const TaskDto({
    required this.id,
    required this.title,
    this.description,
    required this.priority,
    required this.status,
    this.dueDate,
    this.scheduledStart,
    this.scheduledEnd,
    this.estimatedPomodoros = 1,
    this.completedPomodoros = 0,
    this.isRecurring = false,
    this.recurringRule,
    this.parentTaskId,
    this.isGoal = false,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory TaskDto.fromJson(Map<String, dynamic> json) =>
      _$TaskDtoFromJson(json);
  Map<String, dynamic> toJson() => _$TaskDtoToJson(this);

  // ---- Mappers -------------------------------------------------------------

  TaskEntity toEntity() => TaskEntity(
        id: id,
        title: title,
        description: description,
        priority: Priority.values[priority],
        status: TaskStatus.values[status],
        dueDate: dueDate != null ? DateTime.parse(dueDate!) : null,
        scheduledStart:
            scheduledStart != null ? DateTime.parse(scheduledStart!) : null,
        scheduledEnd:
            scheduledEnd != null ? DateTime.parse(scheduledEnd!) : null,
        estimatedPomodoros: estimatedPomodoros,
        completedPomodoros: completedPomodoros,
        isRecurring: isRecurring,
        recurringRule: recurringRule,
        parentTaskId: parentTaskId,
        isGoal: isGoal,
        tags: tags.map((t) => t.toEntity()).toList(),
        createdAt: DateTime.parse(createdAt),
        updatedAt: DateTime.parse(updatedAt),
      );

  static TaskDto fromEntity(TaskEntity entity) => TaskDto(
        id: entity.id,
        title: entity.title,
        description: entity.description,
        priority: entity.priority.index,
        status: entity.status.index,
        dueDate: entity.dueDate?.toIso8601String(),
        scheduledStart: entity.scheduledStart?.toIso8601String(),
        scheduledEnd: entity.scheduledEnd?.toIso8601String(),
        estimatedPomodoros: entity.estimatedPomodoros,
        completedPomodoros: entity.completedPomodoros,
        isRecurring: entity.isRecurring,
        recurringRule: entity.recurringRule,
        parentTaskId: entity.parentTaskId,
        isGoal: entity.isGoal,
        tags: entity.tags.map(TagDto.fromEntity).toList(),
        createdAt: entity.createdAt.toIso8601String(),
        updatedAt: entity.updatedAt.toIso8601String(),
      );
}
