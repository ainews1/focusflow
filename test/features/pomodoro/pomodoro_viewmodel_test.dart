import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';
import 'package:focusflow/features/pomodoro/domain/repositories/pomodoro_repository.dart';
import 'package:focusflow/features/pomodoro/presentation/states/pomodoro_state.dart';
import 'package:focusflow/features/pomodoro/presentation/viewmodels/pomodoro_viewmodel.dart';
import 'package:focusflow/shared/services/timer_alarm.dart';
import 'package:focusflow/shared/services/timer_sound.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockPomodoroRepository extends Mock implements PomodoroRepository {}

class FakeTimerAlarm extends Fake implements TimerAlarm {
  TimerType? pending;
  DateTime? endsAt;

  @override
  Future<void> schedule(TimerType type, DateTime at) async {
    pending = type;
    endsAt = at;
  }

  @override
  Future<void> cancel() async => pending = null;
}

class FakePomodoroSession extends Fake implements PomodoroSession {}

class FakeTimerConfig extends Fake implements TimerConfig {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// A short config so that timer tests don't need to wait 25 minutes.
const _testConfig = TimerConfig(
  workDuration: Duration(seconds: 3),
  shortBreakDuration: Duration(seconds: 2),
  longBreakDuration: Duration(seconds: 4),
  sessionsBeforeLongBreak: 4,
  autoStartBreaks: false,
  autoStartWork: false,
);

void main() {
  late MockPomodoroRepository mockRepo;
  late ProviderContainer container;
  late FakeTimerAlarm alarm;
  var beeps = 0;

  setUpAll(() {
    registerFallbackValue(FakePomodoroSession());
    registerFallbackValue(FakeTimerConfig());
  });

  setUp(() {
    mockRepo = MockPomodoroRepository();
    beeps = 0;
    alarm = FakeTimerAlarm();

    // Default stubs for _init() which runs in build().
    when(() => mockRepo.getConfig())
        .thenAnswer((_) async => const Right(_testConfig));
    when(() => mockRepo.getStats())
        .thenAnswer((_) async => const Right(PomodoroStats()));
    when(() => mockRepo.saveSession(any())).thenAnswer((_) async => Right(
          PomodoroSession(
            id: 'saved',
            type: TimerType.work,
            duration: _testConfig.workDuration,
            startedAt: DateTime.now(),
            wasCompleted: true,
          ),
        ));
    when(() => mockRepo.saveConfig(any()))
        .thenAnswer((_) async => const Right(null));
  });

  tearDown(() {
    container.dispose();
  });

  ProviderContainer createContainer() {
    container = ProviderContainer(
      overrides: [
        pomodoroRepositoryProvider.overrideWithValue(mockRepo),
        timerSoundProvider.overrideWithValue(() async => beeps++),
        timerAlarmProvider.overrideWithValue(alarm),
      ],
    );
    container.listen(pomodoroViewModelProvider, (_, __) {});
    return container;
  }

  // -----------------------------------------------------------------------
  // Tests
  // -----------------------------------------------------------------------

  group('PomodoroViewModel', () {
    test('start sets the end alert, pause and reset remove it', () async {
      createContainer();
      final vm = container.read(pomodoroViewModelProvider.notifier);
      await vm.startFor(null);
      expect(alarm.pending, TimerType.work);
      expect(
        alarm.endsAt!.difference(DateTime.now()).inMilliseconds,
        closeTo(3000, 200),
      );

      vm.pause();
      expect(alarm.pending, isNull);
      vm.resume();
      expect(alarm.pending, TimerType.work);
      vm.reset();
      expect(alarm.pending, isNull);
    });

    test('finishing on its own keeps the alert', () async {
      createContainer();
      await container.read(pomodoroViewModelProvider.notifier).startFor(null);
      await Future<void>.delayed(const Duration(milliseconds: 3500));
      expect(
        container.read(pomodoroViewModelProvider),
        isA<PomodoroBreakTime>(),
      );
      expect(alarm.pending, TimerType.work);
    });

    group('initial state', () {
      test('is idle with config and stats from repository', () async {
        final c = createContainer();
        c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        final state = c.read(pomodoroViewModelProvider);
        expect(state, isA<PomodoroIdle>());

        final idle = state as PomodoroIdle;
        expect(idle.config, equals(_testConfig));
        expect(idle.stats, equals(const PomodoroStats()));
      });

      test('falls back to defaults when repository fails', () async {
        when(() => mockRepo.getConfig()).thenAnswer(
          (_) async => const Left(Failure.cache(message: 'no config')),
        );
        when(() => mockRepo.getStats()).thenAnswer(
          (_) async => const Left(Failure.cache(message: 'no stats')),
        );

        final c = createContainer();
        c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        final state = c.read(pomodoroViewModelProvider) as PomodoroIdle;
        // Falls back to default TimerConfig() and PomodoroStats().
        expect(state.config, isA<TimerConfig>());
        expect(state.stats, isA<PomodoroStats>());
      });
    });

    group('start', () {
      test('transitions to running state with work type', () async {
        final c = createContainer();
        final notifier = c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.start();

        final state = c.read(pomodoroViewModelProvider);
        expect(state, isA<PomodoroRunning>());

        final running = state as PomodoroRunning;
        expect(running.type, TimerType.work);
        expect(running.remaining, _testConfig.workDuration);
        expect(running.total, _testConfig.workDuration);
        expect(running.currentSession, 1);
        expect(running.totalSessions, _testConfig.sessionsBeforeLongBreak);
      });
    });

    group('pause', () {
      test('transitions from running to paused', () async {
        final c = createContainer();
        final notifier = c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.start();
        notifier.pause();

        final state = c.read(pomodoroViewModelProvider);
        expect(state, isA<PomodoroPaused>());

        final paused = state as PomodoroPaused;
        expect(paused.type, TimerType.work);
        expect(paused.remaining, _testConfig.workDuration);
      });

      test('does nothing when not running', () async {
        final c = createContainer();
        final notifier = c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.pause();

        final state = c.read(pomodoroViewModelProvider);
        expect(state, isA<PomodoroIdle>());
      });
    });

    group('resume', () {
      test('continues from paused back to running', () async {
        final c = createContainer();
        final notifier = c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.start();
        notifier.pause();

        expect(c.read(pomodoroViewModelProvider), isA<PomodoroPaused>());

        notifier.resume();

        final state = c.read(pomodoroViewModelProvider);
        expect(state, isA<PomodoroRunning>());
      });
    });

    group('timer counts down', () {
      test('remaining decreases by 1 second each tick', () async {
        final c = createContainer();
        final notifier = c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.start();

        // Wait for at least one tick.
        await Future<void>.delayed(
            const Duration(seconds: 1, milliseconds: 200));

        final state = c.read(pomodoroViewModelProvider);
        expect(state, isA<PomodoroRunning>());

        final running = state as PomodoroRunning;
        expect(
          running.remaining.inSeconds,
          lessThan(_testConfig.workDuration.inSeconds),
        );
      });
    });

    group('work session completes -> break starts', () {
      test('transitions to break after work timer reaches 0', () async {
        final c = createContainer();
        final notifier = c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.start();

        // Wait longer than work duration (3 seconds) for timer to complete.
        await Future<void>.delayed(
          _testConfig.workDuration + const Duration(seconds: 2),
        );

        final state = c.read(pomodoroViewModelProvider);
        // autoStartBreaks is false, so it should be breakTime (waiting for user).
        expect(state, isA<PomodoroBreakTime>());

        final breakState = state as PomodoroBreakTime;
        expect(breakState.type, TimerType.shortBreak);
        expect(breakState.remaining, _testConfig.shortBreakDuration);

        verify(() => mockRepo.saveSession(any())).called(1);
        expect(beeps, 1);
      });
    });

    group('4 sessions trigger long break', () {
      test('transitions to long break after 4 work sessions', () async {
        final c = createContainer();
        final notifier = c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        // Run 4 complete work-then-skip-break cycles.
        for (var i = 0; i < 4; i++) {
          notifier.start();
          // Wait for the work timer to complete.
          await Future<void>.delayed(
            _testConfig.workDuration + const Duration(seconds: 2),
          );

          final midState = c.read(pomodoroViewModelProvider);
          if (i < 3) {
            // Should be short break for sessions 1-3.
            expect(midState, isA<PomodoroBreakTime>());
            // Skip the break to go back to idle.
            notifier.skip();
            // _transitionAfterBreak with autoStartWork=false calls _init().
            await Future<void>.delayed(Duration.zero);
          }
        }

        final state = c.read(pomodoroViewModelProvider);
        expect(state, isA<PomodoroBreakTime>());

        final breakState = state as PomodoroBreakTime;
        expect(breakState.type, TimerType.longBreak);
        expect(breakState.remaining, _testConfig.longBreakDuration);
      });
    });

    group('skip', () {
      test('advances from running work to break', () async {
        final c = createContainer();
        final notifier = c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.start();
        notifier.skip();

        final state = c.read(pomodoroViewModelProvider);
        expect(state, isA<PomodoroBreakTime>());
        expect(beeps, 0, reason: 'skipping is silent');
      });

      test('advances from break to idle (autoStartWork=false)', () async {
        final c = createContainer();
        final notifier = c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.start();
        notifier.skip(); // skip work -> break

        expect(c.read(pomodoroViewModelProvider), isA<PomodoroBreakTime>());

        notifier.skip(); // skip break -> idle (since autoStartWork is false)
        await Future<void>.delayed(Duration.zero);

        final state = c.read(pomodoroViewModelProvider);
        expect(state, isA<PomodoroIdle>());
      });
    });

    group('reset', () {
      test('returns to idle state and resets session count', () async {
        final c = createContainer();
        final notifier = c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.start();
        expect(c.read(pomodoroViewModelProvider), isA<PomodoroRunning>());

        notifier.reset();
        await Future<void>.delayed(Duration.zero);

        final state = c.read(pomodoroViewModelProvider);
        expect(state, isA<PomodoroIdle>());
      });
    });

    group('select task', () {
      test('sets selectedTaskId in idle state', () async {
        final c = createContainer();
        final notifier = c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.selectTask('task-abc');

        final state = c.read(pomodoroViewModelProvider) as PomodoroIdle;
        expect(state.selectedTaskId, 'task-abc');
      });

      test('sets selectedTaskId in running state', () async {
        final c = createContainer();
        final notifier = c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.start();
        notifier.selectTask('task-xyz');

        final state = c.read(pomodoroViewModelProvider) as PomodoroRunning;
        expect(state.selectedTaskId, 'task-xyz');
      });

      test('sets selectedTaskId in paused state', () async {
        final c = createContainer();
        final notifier = c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.start();
        notifier.pause();
        notifier.selectTask('task-paused');

        final state = c.read(pomodoroViewModelProvider) as PomodoroPaused;
        expect(state.selectedTaskId, 'task-paused');
      });

      test('clears selectedTaskId with null', () async {
        final c = createContainer();
        final notifier = c.read(pomodoroViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.selectTask('task-abc');
        notifier.selectTask(null);

        final state = c.read(pomodoroViewModelProvider) as PomodoroIdle;
        expect(state.selectedTaskId, isNull);
      });
    });
  });
}
