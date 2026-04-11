import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';

part 'pomodoro_state.freezed.dart';

@freezed
sealed class PomodoroState with _$PomodoroState {
  const factory PomodoroState.idle({
    required TimerConfig config,
    required PomodoroStats stats,
    String? selectedTaskId,
  }) = PomodoroIdle;

  const factory PomodoroState.running({
    required TimerType type,
    required Duration remaining,
    required Duration total,
    required PomodoroSession session,
    required int currentSession,
    required int totalSessions,
    required TimerConfig config,
    String? selectedTaskId,
  }) = PomodoroRunning;

  const factory PomodoroState.paused({
    required TimerType type,
    required Duration remaining,
    required Duration total,
    required PomodoroSession session,
    required TimerConfig config,
    String? selectedTaskId,
  }) = PomodoroPaused;

  const factory PomodoroState.breakTime({
    required TimerType type,
    required Duration remaining,
    required Duration total,
    required TimerConfig config,
  }) = PomodoroBreakTime;

  const factory PomodoroState.completed({
    required PomodoroSession session,
    required PomodoroStats stats,
  }) = PomodoroCompleted;
}
