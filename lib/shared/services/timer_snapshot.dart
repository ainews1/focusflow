import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';

part 'timer_snapshot.freezed.dart';
part 'timer_snapshot.g.dart';

@freezed
abstract class TimerSnapshot with _$TimerSnapshot {
  const factory TimerSnapshot({
    required bool isRunning,
    required TimerType timerType,
    required Duration remainingDuration,
    required DateTime backgroundedAt,
    required int currentSession,
    required int totalSessions,
    String? selectedTaskId,
  }) = _TimerSnapshot;

  factory TimerSnapshot.fromJson(Map<String, dynamic> json) =>
      _$TimerSnapshotFromJson(json);
}
