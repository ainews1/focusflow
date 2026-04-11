import 'package:focusflow/core/utils/typedefs.dart';
import 'package:focusflow/features/calendar/domain/entities/calendar_entity.dart';

abstract class CalendarRepository {
  ResultFuture<List<TimeBlock>> getTimeBlocksForDate(DateTime date);

  ResultFuture<List<TimeBlock>> getTimeBlocksForRange(
    DateTime start,
    DateTime end,
  );

  ResultFuture<TimeBlock> createTimeBlock(TimeBlock block);

  ResultFuture<TimeBlock> updateTimeBlock(TimeBlock block);

  ResultVoid deleteTimeBlock(String id);
}
