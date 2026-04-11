import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';
import 'package:focusflow/features/pomodoro/domain/repositories/pomodoro_repository.dart';
import 'package:focusflow/features/pomodoro/presentation/states/pomodoro_state.dart';

part 'pomodoro_viewmodel.g.dart';

@riverpod
class PomodoroViewModel extends _$PomodoroViewModel {
  Timer? _ticker;
  int _completedSessions = 0;
  final _uuid = const Uuid();

  @override
  PomodoroState build() {
    ref.onDispose(_disposeTicker);
    _init();
    return const PomodoroState.idle(
      config: TimerConfig(),
      stats: PomodoroStats(),
    );
  }

  PomodoroRepository get _repository =>
      ref.read(pomodoroRepositoryProvider);

  Future<void> _init() async {
    final configResult = await _repository.getConfig();
    final statsResult = await _repository.getStats();

    final config = configResult.fold((_) => const TimerConfig(), (c) => c);
    final stats = statsResult.fold((_) => const PomodoroStats(), (s) => s);

    state = PomodoroState.idle(config: config, stats: stats);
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
        _startTicker(current.remaining);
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

    _startTicker(duration);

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
    _disposeTicker();
    _completedSessions = 0;
    _init();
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

  void _startTicker(Duration remaining) {
    _disposeTicker();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _onTick();
    });
  }

  void _onTick() {
    final current = state;

    switch (current) {
      case PomodoroRunning(:final remaining, :final config, :final session):
        final next = remaining - const Duration(seconds: 1);
        if (next.inSeconds <= 0) {
          _disposeTicker();
          _onTimerComplete(current.type, session, config);
        } else {
          state = current.copyWith(remaining: next);
        }

      case PomodoroBreakTime(:final remaining, :final config):
        final next = remaining - const Duration(seconds: 1);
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
    final breakType =
        isLongBreak ? TimerType.longBreak : TimerType.shortBreak;
    final breakDuration = isLongBreak
        ? config.longBreakDuration
        : config.shortBreakDuration;

    state = PomodoroState.breakTime(
      type: breakType,
      remaining: breakDuration,
      total: breakDuration,
      config: config,
    );

    if (config.autoStartBreaks) {
      _startTicker(breakDuration);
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
      _startTicker(duration);
    } else {
      _init();
    }
  }

  void _disposeTicker() {
    _ticker?.cancel();
    _ticker = null;
  }
}

@riverpod
PomodoroRepository pomodoroRepository(Ref ref) =>
    getIt<PomodoroRepository>();
