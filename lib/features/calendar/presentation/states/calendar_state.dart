import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:focusflow/features/calendar/domain/entities/calendar_entity.dart';

part 'calendar_state.freezed.dart';

@freezed
sealed class CalendarState with _$CalendarState {
  const factory CalendarState.initial() = CalendarInitial;

  const factory CalendarState.loading() = CalendarLoading;

  const factory CalendarState.loaded({
    required DateTime focusedDay,
    required DateTime selectedDay,
    required CalendarViewType viewType,
    required List<TimeBlock> timeBlocks,
    @Default([]) List<String> tasks,
  }) = CalendarLoaded;

  const factory CalendarState.error({
    required String message,
  }) = CalendarError;
}
