import 'package:flutter_test/flutter_test.dart';

import 'package:focusflow/features/quick_add/quick_add_parser.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';

void main() {
  // A Wednesday.
  final now = DateTime(2026, 4, 15, 10);

  test('reads weekday, time and priority out of the title', () {
    final draft = parseQuickAdd('call Jonas Friday 3pm, urgent', now);

    expect(draft.title, 'Call Jonas');
    expect(draft.priority, Priority.critical);
    expect(draft.dueDate, DateTime(2026, 4, 17));
    expect(draft.start, DateTime(2026, 4, 17, 15));
  });

  test('reads tomorrow and pomodoro count', () {
    final draft = parseQuickAdd('mix the track tomorrow 3 pomodoros', now);

    expect(draft.title, 'Mix the track');
    expect(draft.dueDate, DateTime(2026, 4, 16));
    expect(draft.pomodoros, 3);
    expect(draft.start, isNull);
  });

  test('a time without a date means today', () {
    final draft = parseQuickAdd('stretch at 17:30', now);

    expect(draft.start, DateTime(2026, 4, 15, 17, 30));
  });

  test('the same weekday means next week', () {
    final draft = parseQuickAdd('review on Wednesday', now);

    expect(draft.dueDate, DateTime(2026, 4, 22));
  });

  test('leaves plain text and bare numbers alone', () {
    final draft = parseQuickAdd('buy 2 cables for highpass rig', now);

    expect(draft.title, 'Buy 2 cables for highpass rig');
    expect(draft.priority, Priority.medium);
    expect(draft.dueDate, isNull);
    expect(draft.start, isNull);
  });
}
