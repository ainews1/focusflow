import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';
import 'package:focusflow/features/pomodoro/domain/repositories/pomodoro_repository.dart';
import 'package:focusflow/features/pomodoro/presentation/states/pomodoro_state.dart';
import 'package:focusflow/shared/services/timer_alarm.dart';
import 'package:focusflow/shared/services/timer_sound.dart';

part 'pomodoro_viewmodel.g.dart';

// Kept alive so the timer survives switching tabs.
@Riverpod(keepAlive: true)
class PomodoroViewModel extends _$PomodoroViewModel {
  Timer? _ticker;
  DateTime _endsAt = DateTime.now();
  int _completedSessions = 0;
  final _uuid = const Uuid();
  Future<void>? _ready;

  @override
  PomodoroState build() {
    ref.onDispose(_disposeTicker);
    _ready = _init();
    return const PomodoroState.idle(
      config: TimerConfig(),
      stats: PomodoroStats(),
    );
  }

  PomodoroRepository get _repository => ref.read(pomodoroRepositoryProvider);

  /// Start focusing on [taskId], whatever the timer is currently doing.
  Future<void> startFor(String? taskId) async {
    await _ready;
    if (!ref.mounted) return;
    switch (state) {
      case PomodoroRunning():
        selectTask(taskId);
      case PomodoroPaused():
        selectTask(taskId);
        resume();
      case PomodoroIdle():
        selectTask(taskId);
        start();
      case PomodoroBreakTime(:final config):
        _cancelAlarm();
        _goIdle(config);
        selectTask(taskId);
        start();
      case PomodoroCompleted():
        _goIdle(const TimerConfig());
        selectTask(taskId);
        start();
    }
  }

  void _goIdle(TimerConfig config) {
    _disposeTicker();
    state = PomodoroState.idle(config: config, stats: const PomodoroStats());
  }

  Future<void> _init() async {
    final configResult = await _repository.getConfig();
    final statsResult = await _repository.getStats();

    final config = configResult.fold((_) => const TimerConfig(), (c) => c);
    final stats = statsResult.fold((_) => const PomodoroStats(), (s) => s);

    // A timer may have been started while these were loading.
    if (!ref.mounted) return;
    final current = state;
    if (current is! PomodoroIdle) return;
    state = PomodoroState.idle(
      config: config,
      stats: stats,
      selectedTaskId: current.selectedTaskId,
    );
  }

  void start() {
    final current = state;
    TimerConfig cfg;
    String? taskId;

    switch (current) {
      case PomodoroIdle(:final config, :final selectedTaskId):
        cfg = config;
        taskId = selectedTaskId;
      case PomodoroPaused(:final config, :final selectedTaskId):
        cfg = config;
        taskId = selectedTaskId;
        // Resume from paused.
        _startTicker(current.type, current.remaining);
        state = PomodoroState.running(
          type: current.type,
          remaining: current.remaining,
          total: current.total,
          session: current.session,
          currentSession: _completedSessions + 1,
          totalSessions: cfg.sessionsBeforeLongBreak,
          config: cfg,
          selectedTaskId: taskId,
        );
        return;
      default:
        return;
    }

    final duration = cfg.workDuration;
    final session = PomodoroSession(
      id: _uuid.v4(),
      taskId: taskId,
      type: TimerType.work,
      duration: duration,
      startedAt: DateTime.now(),
    );

    _startTicker(TimerType.work, duration);

    state = PomodoroState.running(
      type: TimerType.work,
      remaining: duration,
      total: duration,
      session: session,
      currentSession: _completedSessions + 1,
      totalSessions: cfg.sessionsBeforeLongBreak,
      config: cfg,
      selectedTaskId: taskId,
    );
  }

  void pause() {
    final current = state;
    if (current is! PomodoroRunning) return;

    _disposeTicker();
    _cancelAlarm();

    state = PomodoroState.paused(
      type: current.type,
      remaining: current.remaining,
      total: current.total,
      session: current.session,
      config: current.config,
      selectedTaskId: current.selectedTaskId,
    );
  }

  void resume() => start();

  void skip() {
    _disposeTicker();
    _cancelAlarm();
    final current = state;

    switch (current) {
      case PomodoroRunning(:final config):
        _transitionAfterWork(config);
      case PomodoroBreakTime(:final config):
        _transitionAfterBreak(config);
      default:
        break;
    }
  }

  void reset() {
    final config = switch (state) {
      PomodoroIdle(:final config) ||
      PomodoroRunning(:final config) ||
      PomodoroPaused(:final config) ||
      PomodoroBreakTime(:final config) =>
        config,
      PomodoroCompleted() => const TimerConfig(),
    };
    _completedSessions = 0;
    _cancelAlarm();
    _goIdle(config);
    _ready = _init();
  }

  void selectTask(String? taskId) {
    final current = state;
    switch (current) {
      case PomodoroIdle():
        state = PomodoroState.idle(
          config: current.config,
          stats: current.stats,
          selectedTaskId: taskId,
        );
      case PomodoroRunning():
        state = current.copyWith(selectedTaskId: taskId);
      case PomodoroPaused():
        state = current.copyWith(selectedTaskId: taskId);
      default:
        break;
    }
  }

  Future<void> updateConfig(TimerConfig config) async {
    await _repository.saveConfig(config);
    final current = state;
    if (current is PomodoroIdle) {
      state = current.copyWith(config: config);
    }
  }

  // --- Internal helpers ---

  void _startTicker(TimerType type, Duration remaining) {
    _disposeTicker();
    _endsAt = DateTime.now().add(remaining);
    unawaited(ref.read(timerAlarmProvider).schedule(type, _endsAt));
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _onTick();
    });
  }

  void _cancelAlarm() => unawaited(ref.read(timerAlarmProvider).cancel());

  /// Read from the clock, because ticks stop while the app is suspended.
  Duration get _remaining => Duration(
        seconds:
            (_endsAt.difference(DateTime.now()).inMilliseconds / 1000).round(),
      );

  void _onTick() {
    final current = state;

    switch (current) {
      case PomodoroRunning(:final config, :final session):
        final next = _remaining;
        if (next.inSeconds <= 0) {
          _disposeTicker();
          _onTimerComplete(current.type, session, config);
        } else {
          state = current.copyWith(remaining: next);
        }

      case PomodoroBreakTime(:final config):
        final next = _remaining;
        if (next.inSeconds <= 0) {
          _disposeTicker();
          _transitionAfterBreak(config);
        } else {
          state = current.copyWith(remaining: next);
        }

      default:
        _disposeTicker();
    }
  }

  Future<void> _onTimerComplete(
    TimerType type,
    PomodoroSession session,
    TimerConfig config,
  ) async {
    if (type == TimerType.work) {
      unawaited(ref.read(timerSoundProvider)());
      _completedSessions++;
      final completedSession = session.copyWith(
        completedAt: DateTime.now(),
        wasCompleted: true,
      );
      await _repository.saveSession(completedSession);

      _transitionAfterWork(config);
    } else {
      _transitionAfterBreak(config);
    }
  }

  void _transitionAfterWork(TimerConfig config) {
    final isLongBreak =
        _completedSessions % config.sessionsBeforeLongBreak == 0;
    final breakType = isLongBreak ? TimerType.longBreak : TimerType.shortBreak;
    final breakDuration =
        isLongBreak ? config.longBreakDuration : config.shortBreakDuration;

    state = PomodoroState.breakTime(
      type: breakType,
      remaining: breakDuration,
      total: breakDuration,
      config: config,
    );

    if (config.autoStartBreaks) {
      _startTicker(breakType, breakDuration);
    }
  }

  void _transitionAfterBreak(TimerConfig config) {
    if (config.autoStartWork) {
      final duration = config.workDuration;
      final session = PomodoroSession(
        id: _uuid.v4(),
        type: TimerType.work,
        duration: duration,
        startedAt: DateTime.now(),
      );
      state = PomodoroState.running(
        type: TimerType.work,
        remaining: duration,
        total: duration,
        session: session,
        currentSession: _completedSessions + 1,
        totalSessions: config.sessionsBeforeLongBreak,
        config: config,
      );
      _startTicker(TimerType.work, duration);
    } else {
      _goIdle(config);
      _ready = _init();
    }
  }

  void _disposeTicker() {
    _ticker?.cancel();
    _ticker = null;
  }
}

@riverpod
PomodoroRepository pomodoroRepository(Ref ref) => getIt<PomodoroRepository>();
