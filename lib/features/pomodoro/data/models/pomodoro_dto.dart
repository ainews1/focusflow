import 'package:json_annotation/json_annotation.dart';

import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';

part 'pomodoro_dto.g.dart';

// ---------------------------------------------------------------------------
// PomodoroSessionDto
// ---------------------------------------------------------------------------

@JsonSerializable()
class PomodoroSessionDto {
  final String id;
  final String? taskId;

  /// Stored as int: 0=work, 1=shortBreak, 2=longBreak
  final int type;

  /// Duration stored as total seconds.
  final int duration;

  /// ISO 8601 string.
  final String startedAt;
  final String? completedAt;
  final bool wasCompleted;

  const PomodoroSessionDto({
    required this.id,
    this.taskId,
    required this.type,
    required this.duration,
    required this.startedAt,
    this.completedAt,
    this.wasCompleted = false,
  });

  factory PomodoroSessionDto.fromJson(Map<String, dynamic> json) =>
      _$PomodoroSessionDtoFromJson(json);
  Map<String, dynamic> toJson() => _$PomodoroSessionDtoToJson(this);

  // ---- Mappers -------------------------------------------------------------

  PomodoroSession toEntity() => PomodoroSession(
        id: id,
        taskId: taskId,
        type: TimerType.values[type],
        duration: Duration(seconds: duration),
        startedAt: DateTime.parse(startedAt),
        completedAt:
            completedAt != null ? DateTime.parse(completedAt!) : null,
        wasCompleted: wasCompleted,
      );

  static PomodoroSessionDto fromEntity(PomodoroSession entity) =>
      PomodoroSessionDto(
        id: entity.id,
        taskId: entity.taskId,
        type: entity.type.index,
        duration: entity.duration.inSeconds,
        startedAt: entity.startedAt.toIso8601String(),
        completedAt: entity.completedAt?.toIso8601String(),
        wasCompleted: entity.wasCompleted,
      );
}

// ---------------------------------------------------------------------------
// TimerConfigDto
// ---------------------------------------------------------------------------

@JsonSerializable()
class TimerConfigDto {
  /// All durations stored as total seconds.
  final int workDuration;
  final int shortBreakDuration;
  final int longBreakDuration;
  final int sessionsBeforeLongBreak;
  final bool autoStartBreaks;
  final bool autoStartWork;

  const TimerConfigDto({
    this.workDuration = 25 * 60,
    this.shortBreakDuration = 5 * 60,
    this.longBreakDuration = 15 * 60,
    this.sessionsBeforeLongBreak = 4,
    this.autoStartBreaks = true,
    this.autoStartWork = false,
  });

  factory TimerConfigDto.fromJson(Map<String, dynamic> json) =>
      _$TimerConfigDtoFromJson(json);
  Map<String, dynamic> toJson() => _$TimerConfigDtoToJson(this);

  // ---- Mappers -------------------------------------------------------------

  TimerConfig toEntity() => TimerConfig(
        workDuration: Duration(seconds: workDuration),
        shortBreakDuration: Duration(seconds: shortBreakDuration),
        longBreakDuration: Duration(seconds: longBreakDuration),
        sessionsBeforeLongBreak: sessionsBeforeLongBreak,
        autoStartBreaks: autoStartBreaks,
        autoStartWork: autoStartWork,
      );

  static TimerConfigDto fromEntity(TimerConfig entity) => TimerConfigDto(
        workDuration: entity.workDuration.inSeconds,
        shortBreakDuration: entity.shortBreakDuration.inSeconds,
        longBreakDuration: entity.longBreakDuration.inSeconds,
        sessionsBeforeLongBreak: entity.sessionsBeforeLongBreak,
        autoStartBreaks: entity.autoStartBreaks,
        autoStartWork: entity.autoStartWork,
      );
}
