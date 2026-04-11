import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/features/calendar/domain/entities/calendar_entity.dart';
import 'package:focusflow/features/calendar/domain/repositories/calendar_repository.dart';
import 'package:focusflow/features/calendar/presentation/states/calendar_state.dart';

part 'calendar_viewmodel.g.dart';

@riverpod
class CalendarViewModel extends _$CalendarViewModel {
  @override
  CalendarState build() {
    final now = DateTime.now();
    _loadTimeBlocks(now);
    return const CalendarState.initial();
  }

  CalendarRepository get _repository => ref.read(calendarRepositoryProvider);

  Future<void> _loadTimeBlocks(DateTime day) async {
    state = const CalendarState.loading();

    final startOfDay = DateTime(day.year, day.month, day.day);
    final endOfDay = DateTime(day.year, day.month, day.day, 23, 59, 59);

    final result = await _repository.getTimeBlocksForRange(
      startOfDay,
      endOfDay,
    );

    result.fold(
      (failure) => state = CalendarState.error(message: failure.toString()),
      (blocks) => state = CalendarState.loaded(
        focusedDay: day,
        selectedDay: day,
        viewType: CalendarViewType.month,
        timeBlocks: blocks,
      ),
    );
  }

  Future<void> selectDay(DateTime day) async {
    final current = state;
    switch (current) {
      case CalendarLoaded():
        state = current.copyWith(selectedDay: day);
        await _loadDayBlocks(day, current.viewType);
      default:
        await _loadTimeBlocks(day);
    }
  }

  void changeView(CalendarViewType viewType) {
    final current = state;
    if (current is CalendarLoaded) {
      state = current.copyWith(viewType: viewType);
    }
  }

  Future<void> moveTimeBlock(
    String id,
    DateTime newStart,
    DateTime newEnd,
  ) async {
    final current = state;
    if (current is! CalendarLoaded) return;

    final blockIndex = current.timeBlocks.indexWhere((b) => b.id == id);
    if (blockIndex == -1) return;

    final updatedBlock = current.timeBlocks[blockIndex].copyWith(
      startTime: newStart,
      endTime: newEnd,
    );

    final result = await _repository.updateTimeBlock(updatedBlock);

    result.fold(
      (failure) => state = CalendarState.error(message: failure.toString()),
      (block) {
        final updatedBlocks = List<TimeBlock>.from(current.timeBlocks);
        updatedBlocks[blockIndex] = block;
        state = current.copyWith(timeBlocks: updatedBlocks);
      },
    );
  }

  Future<void> loadMonth(DateTime month) async {
    state = const CalendarState.loading();

    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

    final result = await _repository.getTimeBlocksForRange(start, end);

    result.fold(
      (failure) => state = CalendarState.error(message: failure.toString()),
      (blocks) => state = CalendarState.loaded(
        focusedDay: month,
        selectedDay: month,
        viewType: CalendarViewType.month,
        timeBlocks: blocks,
      ),
    );
  }

  Future<void> _loadDayBlocks(
    DateTime day,
    CalendarViewType currentView,
  ) async {
    final startOfDay = DateTime(day.year, day.month, day.day);
    final endOfDay = DateTime(day.year, day.month, day.day, 23, 59, 59);

    final result = await _repository.getTimeBlocksForRange(
      startOfDay,
      endOfDay,
    );

    result.fold(
      (failure) => state = CalendarState.error(message: failure.toString()),
      (blocks) => state = CalendarState.loaded(
        focusedDay: day,
        selectedDay: day,
        viewType: currentView,
        timeBlocks: blocks,
      ),
    );
  }
}

@riverpod
CalendarRepository calendarRepository(Ref ref) =>
    getIt<CalendarRepository>();
