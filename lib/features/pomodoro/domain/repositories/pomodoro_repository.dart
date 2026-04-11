import 'package:focusflow/core/utils/typedefs.dart';
import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';

abstract class PomodoroRepository {
  ResultFuture<PomodoroSession> saveSession(PomodoroSession session);

  ResultFuture<List<PomodoroSession>> getSessionsByDate(DateTime date);

  ResultFuture<List<PomodoroSession>> getSessionsByTask(String taskId);

  ResultFuture<PomodoroStats> getStats();

  ResultFuture<TimerConfig> getConfig();

  ResultVoid saveConfig(TimerConfig config);
}
