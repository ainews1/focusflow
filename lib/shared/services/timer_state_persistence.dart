import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';
import 'package:focusflow/shared/services/timer_snapshot.dart';

/// Persists and restores timer state to/from SharedPreferences
/// so the Pomodoro timer can survive app backgrounding.
@injectable
class TimerStatePersistence {
  TimerStatePersistence(this._prefs);

  final SharedPreferences _prefs;

  static const _keyIsRunning = 'timer_is_running';
  static const _keyTimerType = 'timer_type';
  static const _keyRemainingSeconds = 'timer_remaining_seconds';
  static const _keyBackgroundedAt = 'timer_backgrounded_at';
  static const _keyCurrentSession = 'timer_current_session';
  static const _keyTotalSessions = 'timer_total_sessions';
  static const _keySelectedTaskId = 'timer_selected_task_id';

  /// Saves the current timer state as a [TimerSnapshot].
  Future<void> save(TimerSnapshot snapshot) async {
    await Future.wait([
      _prefs.setBool(_keyIsRunning, snapshot.isRunning),
      _prefs.setInt(_keyTimerType, snapshot.timerType.index),
      _prefs.setInt(
        _keyRemainingSeconds,
        snapshot.remainingDuration.inSeconds,
      ),
      _prefs.setString(
        _keyBackgroundedAt,
        snapshot.backgroundedAt.toIso8601String(),
      ),
      _prefs.setInt(_keyCurrentSession, snapshot.currentSession),
      _prefs.setInt(_keyTotalSessions, snapshot.totalSessions),
      if (snapshot.selectedTaskId != null)
        _prefs.setString(_keySelectedTaskId, snapshot.selectedTaskId!)
      else
        _prefs.remove(_keySelectedTaskId),
    ]);
  }

  /// Restores a previously saved [TimerSnapshot], or `null` if none exists.
  TimerSnapshot? restore() {
    final isRunning = _prefs.getBool(_keyIsRunning);
    final timerTypeIndex = _prefs.getInt(_keyTimerType);
    final remainingSeconds = _prefs.getInt(_keyRemainingSeconds);
    final backgroundedAtStr = _prefs.getString(_keyBackgroundedAt);
    final currentSession = _prefs.getInt(_keyCurrentSession);
    final totalSessions = _prefs.getInt(_keyTotalSessions);

    if (isRunning == null ||
        timerTypeIndex == null ||
        remainingSeconds == null ||
        backgroundedAtStr == null ||
        currentSession == null ||
        totalSessions == null) {
      return null;
    }

    final backgroundedAt = DateTime.tryParse(backgroundedAtStr);
    if (backgroundedAt == null) return null;

    return TimerSnapshot(
      isRunning: isRunning,
      timerType: TimerType.values[timerTypeIndex],
      remainingDuration: Duration(seconds: remainingSeconds),
      backgroundedAt: backgroundedAt,
      currentSession: currentSession,
      totalSessions: totalSessions,
      selectedTaskId: _prefs.getString(_keySelectedTaskId),
    );
  }

  /// Clears all persisted timer state.
  Future<void> clear() async {
    await Future.wait([
      _prefs.remove(_keyIsRunning),
      _prefs.remove(_keyTimerType),
      _prefs.remove(_keyRemainingSeconds),
      _prefs.remove(_keyBackgroundedAt),
      _prefs.remove(_keyCurrentSession),
      _prefs.remove(_keyTotalSessions),
      _prefs.remove(_keySelectedTaskId),
    ]);
  }
}
