import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/features/calendar/domain/entities/calendar_entity.dart';
import 'package:focusflow/features/calendar/domain/repositories/calendar_repository.dart';
import 'package:focusflow/features/calendar/presentation/states/calendar_state.dart';
import 'package:focusflow/features/calendar/presentation/viewmodels/calendar_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockCalendarRepository extends Mock implements CalendarRepository {}

class FakeTimeBlock extends Fake implements TimeBlock {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

TimeBlock _block({
  String id = 'block-1',
  String title = 'Focus Time',
  DateTime? start,
  DateTime? end,
}) {
  final s = start ?? DateTime(2026, 4, 11, 9, 0);
  final e = end ?? DateTime(2026, 4, 11, 10, 0);
  return TimeBlock(
    id: id,
    title: title,
    startTime: s,
    endTime: e,
  );
}

void main() {
  late MockCalendarRepository mockRepo;
  late ProviderContainer container;

  setUpAll(() {
    registerFallbackValue(FakeTimeBlock());
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    mockRepo = MockCalendarRepository();
  });

  tearDown(() {
    container.dispose();
  });

  /// Creates a container with the mock repository and keeps a listener
  /// on the calendar VM provider to prevent auto-dispose.
  ProviderContainer createContainer({
    bool initialLoadFails = false,
    List<TimeBlock> initialBlocks = const [],
  }) {
    if (initialLoadFails) {
      when(() => mockRepo.getTimeBlocksForRange(any(), any())).thenAnswer(
        (_) async =>
            const Left(Failure.server(message: 'failed to load')),
      );
    } else {
      when(() => mockRepo.getTimeBlocksForRange(any(), any()))
          .thenAnswer((_) async => Right(initialBlocks));
    }

    container = ProviderContainer(
      overrides: [
        calendarRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
    container.listen(calendarViewModelProvider, (_, __) {});
    return container;
  }

  // -----------------------------------------------------------------------
  // Tests
  // -----------------------------------------------------------------------

  group('CalendarViewModel', () {
    group('initial load', () {
      test('emits loaded state with time blocks for today', () async {
        final blocks = [_block(id: '1'), _block(id: '2')];

        final c = createContainer(initialBlocks: blocks);
        await Future<void>.delayed(Duration.zero);

        final state = c.read(calendarViewModelProvider);
        expect(state, isA<CalendarLoaded>());

        final loaded = state as CalendarLoaded;
        expect(loaded.timeBlocks, equals(blocks));
        expect(loaded.viewType, CalendarViewType.month);
      });

      test('emits error state when initial load fails', () async {
        final c = createContainer(initialLoadFails: true);
        await Future<void>.delayed(Duration.zero);

        final state = c.read(calendarViewModelProvider);
        expect(state, isA<CalendarError>());
        expect(
          (state as CalendarError).message,
          contains('failed to load'),
        );
      });
    });

    group('select day', () {
      test('updates selectedDay and loads blocks for that day', () async {
        final c = createContainer();
        final notifier = c.read(calendarViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        final newDay = DateTime(2026, 4, 15);
        final newBlocks = [_block(id: 'new-1', title: 'New Day Block')];
        when(() => mockRepo.getTimeBlocksForRange(any(), any()))
            .thenAnswer((_) async => Right(newBlocks));

        await notifier.selectDay(newDay);

        final state = c.read(calendarViewModelProvider) as CalendarLoaded;
        expect(state.selectedDay, equals(newDay));
        expect(state.timeBlocks, equals(newBlocks));
      });

      test('falls back to _loadTimeBlocks when state is not loaded',
          () async {
        final c = createContainer(initialLoadFails: true);
        final notifier = c.read(calendarViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        // State is CalendarError now. Selecting a day should try _loadTimeBlocks.
        when(() => mockRepo.getTimeBlocksForRange(any(), any()))
            .thenAnswer((_) async => const Right(<TimeBlock>[]));

        await notifier.selectDay(DateTime(2026, 4, 20));

        final state = c.read(calendarViewModelProvider);
        expect(state, isA<CalendarLoaded>());
      });
    });

    group('change view type', () {
      test('updates viewType in loaded state', () async {
        final c = createContainer();
        final notifier = c.read(calendarViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.changeView(CalendarViewType.week);

        final state = c.read(calendarViewModelProvider) as CalendarLoaded;
        expect(state.viewType, CalendarViewType.week);
      });

      test('changes to day view', () async {
        final c = createContainer();
        final notifier = c.read(calendarViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.changeView(CalendarViewType.day);

        final state = c.read(calendarViewModelProvider) as CalendarLoaded;
        expect(state.viewType, CalendarViewType.day);
      });

      test('does nothing when state is not loaded', () async {
        final c = createContainer(initialLoadFails: true);
        final notifier = c.read(calendarViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        notifier.changeView(CalendarViewType.week);

        final state = c.read(calendarViewModelProvider);
        expect(state, isA<CalendarError>());
      });
    });

    group('move time block', () {
      test('updates block times and persists via repository', () async {
        final block = _block(
          id: 'block-1',
          start: DateTime(2026, 4, 11, 9, 0),
          end: DateTime(2026, 4, 11, 10, 0),
        );

        final c = createContainer(initialBlocks: [block]);
        final notifier = c.read(calendarViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        final newStart = DateTime(2026, 4, 11, 14, 0);
        final newEnd = DateTime(2026, 4, 11, 15, 0);
        final movedBlock = block.copyWith(startTime: newStart, endTime: newEnd);

        when(() => mockRepo.updateTimeBlock(any()))
            .thenAnswer((_) async => Right(movedBlock));

        await notifier.moveTimeBlock('block-1', newStart, newEnd);

        final state = c.read(calendarViewModelProvider) as CalendarLoaded;
        expect(state.timeBlocks.first.startTime, equals(newStart));
        expect(state.timeBlocks.first.endTime, equals(newEnd));
        verify(() => mockRepo.updateTimeBlock(any())).called(1);
      });

      test('emits error when repository update fails', () async {
        final block = _block(id: 'block-1');

        final c = createContainer(initialBlocks: [block]);
        final notifier = c.read(calendarViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        when(() => mockRepo.updateTimeBlock(any())).thenAnswer(
          (_) async =>
              const Left(Failure.server(message: 'update failed')),
        );

        await notifier.moveTimeBlock(
          'block-1',
          DateTime(2026, 4, 11, 14, 0),
          DateTime(2026, 4, 11, 15, 0),
        );

        final state = c.read(calendarViewModelProvider);
        expect(state, isA<CalendarError>());
      });

      test('does nothing when block id is not found', () async {
        final block = _block(id: 'block-1');

        final c = createContainer(initialBlocks: [block]);
        final notifier = c.read(calendarViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        await notifier.moveTimeBlock(
          'nonexistent',
          DateTime(2026, 4, 11, 14, 0),
          DateTime(2026, 4, 11, 15, 0),
        );

        final state = c.read(calendarViewModelProvider) as CalendarLoaded;
        expect(state.timeBlocks.first.id, 'block-1');
        verifyNever(() => mockRepo.updateTimeBlock(any()));
      });
    });

    group('load month data', () {
      test('loads blocks for entire month range', () async {
        final c = createContainer();
        final notifier = c.read(calendarViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        final monthBlocks = [
          _block(id: 'm1', start: DateTime(2026, 5, 1, 9, 0)),
          _block(id: 'm2', start: DateTime(2026, 5, 15, 14, 0)),
        ];
        when(() => mockRepo.getTimeBlocksForRange(any(), any()))
            .thenAnswer((_) async => Right(monthBlocks));

        await notifier.loadMonth(DateTime(2026, 5));

        final state = c.read(calendarViewModelProvider) as CalendarLoaded;
        expect(state.timeBlocks, equals(monthBlocks));
        expect(state.viewType, CalendarViewType.month);
      });

      test('emits error when month load fails', () async {
        final c = createContainer();
        final notifier = c.read(calendarViewModelProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        when(() => mockRepo.getTimeBlocksForRange(any(), any())).thenAnswer(
          (_) async =>
              const Left(Failure.network(message: 'offline')),
        );

        await notifier.loadMonth(DateTime(2026, 5));

        final state = c.read(calendarViewModelProvider);
        expect(state, isA<CalendarError>());
      });
    });
  });
}
