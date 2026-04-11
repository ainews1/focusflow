import 'package:freezed_annotation/freezed_annotation.dart';

part 'calendar_entity.freezed.dart';
part 'calendar_entity.g.dart';

enum CalendarViewType { month, week, day }

@freezed
abstract class TimeBlock with _$TimeBlock {
  const factory TimeBlock({
    required String id,
    String? taskId,
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    @Default(0xFF6750A4) int color,
  }) = _TimeBlock;

  factory TimeBlock.fromJson(Map<String, dynamic> json) =>
      _$TimeBlockFromJson(json);
}
