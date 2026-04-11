import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:focusflow/core/constants/app_constants.dart';

part 'pomodoro_entity.freezed.dart';
part 'pomodoro_entity.g.dart';

enum TimerType { work, shortBreak, longBreak }

enum TimerStatus { idle, running, paused, completed }

@freezed
abstract class PomodoroSession with _$PomodoroSession {
  const factory PomodoroSession({
    required String id,
    String? taskId,
    required TimerType type,
    required Duration duration,
    required DateTime startedAt,
    DateTime? completedAt,
    @Default(false) bool wasCompleted,
  }) = _PomodoroSession;

  factory PomodoroSession.fromJson(Map<String, dynamic> json) =>
      _$PomodoroSessionFromJson(json);
}

@freezed
abstract class TimerConfig with _$TimerConfig {
  const factory TimerConfig({
    @Default(AppConstants.defaultWorkDuration) Duration workDuration,
    @Default(AppConstants.defaultShortBreak) Duration shortBreakDuration,
    @Default(AppConstants.defaultLongBreak) Duration longBreakDuration,
    @Default(AppConstants.sessionsBeforeLongBreak) int sessionsBeforeLongBreak,
    @Default(true) bool autoStartBreaks,
    @Default(false) bool autoStartWork,
  }) = _TimerConfig;

  factory TimerConfig.fromJson(Map<String, dynamic> json) =>
      _$TimerConfigFromJson(json);
}

@freezed
abstract class PomodoroStats with _$PomodoroStats {
  const factory PomodoroStats({
    @Default(0) int totalSessions,
    @Default(Duration.zero) Duration totalFocusTime,
    @Default(0) int currentStreak,
    @Default(0) int longestStreak,
    @Default(0) int todaySessions,
  }) = _PomodoroStats;

  factory PomodoroStats.fromJson(Map<String, dynamic> json) =>
      _$PomodoroStatsFromJson(json);
}
