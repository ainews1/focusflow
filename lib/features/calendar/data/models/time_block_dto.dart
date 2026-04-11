import 'package:json_annotation/json_annotation.dart';

import 'package:focusflow/features/calendar/domain/entities/calendar_entity.dart';

part 'time_block_dto.g.dart';

@JsonSerializable()
class TimeBlockDto {
  final String id;
  final String? taskId;
  final String title;

  /// ISO 8601 string for JSON serialisation.
  final String startTime;
  final String endTime;

  /// ARGB color value stored as int.
  final int color;

  const TimeBlockDto({
    required this.id,
    this.taskId,
    required this.title,
    required this.startTime,
    required this.endTime,
    this.color = 0xFF6750A4,
  });

  factory TimeBlockDto.fromJson(Map<String, dynamic> json) =>
      _$TimeBlockDtoFromJson(json);
  Map<String, dynamic> toJson() => _$TimeBlockDtoToJson(this);

  // ---- Mappers -------------------------------------------------------------

  TimeBlock toEntity() => TimeBlock(
        id: id,
        taskId: taskId,
        title: title,
        startTime: DateTime.parse(startTime),
        endTime: DateTime.parse(endTime),
        color: color,
      );

  static TimeBlockDto fromEntity(TimeBlock entity) => TimeBlockDto(
        id: entity.id,
        taskId: entity.taskId,
        title: entity.title,
        startTime: entity.startTime.toIso8601String(),
        endTime: entity.endTime.toIso8601String(),
        color: entity.color,
      );
}
