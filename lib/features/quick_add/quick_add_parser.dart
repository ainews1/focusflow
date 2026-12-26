import 'package:focusflow/features/task/domain/entities/task_entity.dart';

/// A task extracted from free text, not yet saved.
class TaskDraft {
  const TaskDraft({
    required this.title,
    this.priority = Priority.medium,
    this.dueDate,
    this.start,
    this.pomodoros = 1,
    this.description,
  });

  final String title;
  final Priority priority;
  final DateTime? dueDate;
  final DateTime? start;
  final int pomodoros;
  final String? description;

  /// Builds a draft from the arguments of a `create_task` tool call.
  factory TaskDraft.fromArguments(Map<String, dynamic> args, DateTime now) {
    final parsed = DateTime.tryParse(args['due_date'] as String? ?? '');
    final due =
        parsed == null ? null : DateTime(parsed.year, parsed.month, parsed.day);
    final time = RegExp(r'^(\d{1,2}):(\d{2})$')
        .firstMatch(args['start_time'] as String? ?? '');
    final day = due ?? DateTime(now.year, now.month, now.day);
    return TaskDraft(
      title: (args['title'] as String? ?? '').trim(),
      description: args['description'] as String?,
      priority: Priority.values.firstWhere(
        (p) => p.name == args['priority'],
        orElse: () => Priority.medium,
      ),
      dueDate: time != null ? day : due,
      start: time == null
          ? null
          : DateTime(
              day.year,
              day.month,
              day.day,
              int.parse(time.group(1)!),
              int.parse(time.group(2)!),
            ),
      pomodoros:
          ((args['estimated_pomodoros'] as num?)?.toInt() ?? 1).clamp(1, 100),
    );
  }
}

const _weekdays = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

/// Offline fallback for quick add. Understands English priority words, dates
/// (today, tomorrow, weekdays, "in 3 days", ISO), times and pomodoro counts.
TaskDraft parseQuickAdd(String input, DateTime now) {
  var text = ' ${input.trim()} ';
  final today = DateTime(now.year, now.month, now.day);

  RegExpMatch? take(String pattern) {
    final match = RegExp(pattern, caseSensitive: false).firstMatch(text);
    if (match != null) text = text.replaceRange(match.start, match.end, ' ');
    return match;
  }

  var priority = Priority.medium;
  if (take(r'[\s,]+(urgent|critical|asap)(?=[\s,.!]|$)') != null) {
    priority = Priority.critical;
  } else if (take(r'[\s,]+(high priority|important|!high)(?=[\s,.!]|$)') !=
      null) {
    priority = Priority.high;
  } else if (take(r'[\s,]+(low priority|someday|!low)(?=[\s,.!]|$)') != null) {
    priority = Priority.low;
  }

  var pomodoros = 1;
  final count = take(r'[\s,]+(\d{1,2})\s*(pomodoros?|poms?)(?=[\s,.!]|$)');
  if (count != null) {
    pomodoros = int.parse(count.group(1)!).clamp(1, 100);
  }

  DateTime? due;
  final iso = take(r'[\s,]+(?:on |by )?(\d{4}-\d{2}-\d{2})(?=[\s,.!]|$)');
  if (iso != null) {
    due = DateTime.tryParse(iso.group(1)!);
  } else if (take(r'[\s,]+(today|tonight)(?=[\s,.!]|$)') != null) {
    due = today;
  } else if (take(r'[\s,]+tomorrow(?=[\s,.!]|$)') != null) {
    due = DateTime(today.year, today.month, today.day + 1);
  } else {
    final inDays = take(r'[\s,]+in (\d{1,3}) days?(?=[\s,.!]|$)');
    if (inDays != null) {
      due = DateTime(
        today.year,
        today.month,
        today.day + int.parse(inDays.group(1)!),
      );
    } else {
      final weekday = take(
        '[\\s,]+(?:on |by |next )?(${_weekdays.join('|')})(?=[\\s,.!]|\$)',
      );
      if (weekday != null) {
        final target = _weekdays.indexOf(weekday.group(1)!.toLowerCase()) + 1;
        var ahead = (target - today.weekday) % 7;
        if (ahead == 0) ahead = 7;
        due = DateTime(today.year, today.month, today.day + ahead);
      }
    }
  }

  // "at 15", "at 3:30pm", "3pm" or "15:00".
  DateTime? start;
  final time = take(
    r'[\s,]+(?:at (\d{1,2})(?::(\d{2}))?\s*(am|pm)?'
    r'|(\d{1,2})(?::(\d{2}))?\s*(am|pm)'
    r'|(\d{1,2}):(\d{2}))(?=[\s,.!]|$)',
  );
  if (time != null) {
    var hour = int.parse(time.group(1) ?? time.group(4) ?? time.group(7)!);
    final minute = int.parse(
      time.group(2) ?? time.group(5) ?? time.group(8) ?? '0',
    );
    final half = (time.group(3) ?? time.group(6))?.toLowerCase();
    if (half == 'pm' && hour < 12) hour += 12;
    if (half == 'am' && hour == 12) hour = 0;
    if (hour < 24 && minute < 60) {
      final day = due ?? today;
      due = day;
      start = DateTime(day.year, day.month, day.day, hour, minute);
    }
  }

  final title = text
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceAll(RegExp(r'^[,.\-: ]+|[,\-: ]+$'), '');
  return TaskDraft(
    title: title.isEmpty
        ? input.trim()
        : title[0].toUpperCase() + title.substring(1),
    priority: priority,
    dueDate: due,
    start: start,
    pomodoros: pomodoros,
  );
}
