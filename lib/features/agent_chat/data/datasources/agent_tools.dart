import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import 'package:focusflow/features/agent_chat/data/datasources/agent_memory.dart';
import 'package:focusflow/features/agent_chat/data/datasources/providers/llm_provider.dart';
import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';
import 'package:focusflow/features/pomodoro/domain/repositories/pomodoro_repository.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/domain/repositories/task_repository.dart';

const _uuid = Uuid();
const _priorities = ['low', 'medium', 'high', 'critical'];
const _statuses = ['todo', 'inProgress', 'done'];

Map<String, dynamic> _object(
  Map<String, dynamic> properties, [
  List<String> required = const [],
]) =>
    {'type': 'object', 'properties': properties, 'required': required};

Map<String, dynamic> _string(String description) =>
    {'type': 'string', 'description': description};

Map<String, dynamic> _enum(List<String> values) =>
    {'type': 'string', 'enum': values};

const _int = {'type': 'integer'};
const _bool = {'type': 'boolean'};

Map<String, dynamic> _subtaskSchema({bool nested = true}) => {
      'type': 'array',
      'items': _object(
        {
          'title': _string('Short, concrete, actionable.'),
          'description': _string('Optional detail.'),
          'priority': _enum(_priorities),
          'estimated_pomodoros': _int,
          if (nested) 'subtasks': _subtaskSchema(nested: false),
        },
        ['title'],
      ),
    };

/// The actions the agent can take on the user's data.
final List<LlmTool> agentTools = [
  LlmTool(
    name: 'list_tasks',
    description: 'List tasks with their IDs. Call this before updating, '
        'deleting or scheduling tasks.',
    schema: _object({
      'query': _string('Only tasks whose title or description contains this.'),
      'status': _enum(_statuses),
      'include_done': _bool,
    }),
  ),
  LlmTool(
    name: 'create_task',
    description: 'Create one task.',
    schema: _object(
      {
        'title': _string('Short title.'),
        'description': _string('Optional detail.'),
        'priority': _enum(_priorities),
        'due_date': _string('YYYY-MM-DD'),
        'start_time': _string('HH:mm. Puts the task in the calendar on '
            'due_date (today if omitted).'),
        'estimated_pomodoros': _int,
        'parent_id': _string('ID of a goal or task to nest this under.'),
      },
      ['title'],
    ),
  ),
  LlmTool(
    name: 'update_task',
    description: 'Change fields of an existing task.',
    schema: _object(
      {
        'task_id': _string('ID from list_tasks.'),
        'title': _string('New title.'),
        'description': _string('New description.'),
        'priority': _enum(_priorities),
        'status': _enum(_statuses),
        'due_date': _string('YYYY-MM-DD, or "none" to clear.'),
        'estimated_pomodoros': _int,
        'clear_schedule': _bool,
      },
      ['task_id'],
    ),
  ),
  LlmTool(
    name: 'delete_task',
    description: 'Ask to delete a task and its subtasks. Nothing is deleted '
        'until the user presses the confirm button that appears.',
    schema: _object({'task_id': _string('ID from list_tasks.')}, ['task_id']),
  ),
  LlmTool(
    name: 'get_schedule',
    description: 'Calendar blocks and tasks due on a date.',
    schema: _object({'date': _string('YYYY-MM-DD')}, ['date']),
  ),
  LlmTool(
    name: 'plan_day',
    description: 'Write time blocks for existing tasks into the calendar. '
        'Call list_tasks and get_schedule first. Blocks must not overlap. '
        'Leave short gaps for breaks.',
    schema: _object(
      {
        'date': _string('YYYY-MM-DD'),
        'blocks': {
          'type': 'array',
          'items': _object(
            {
              'task_id': _string('ID from list_tasks.'),
              'start': _string('HH:mm'),
              'end': _string('HH:mm'),
            },
            ['task_id', 'start', 'end'],
          ),
        },
        'replace_existing': {
          'type': 'boolean',
          'description': 'Clear other blocks already on that date first.',
        },
      },
      ['date', 'blocks'],
    ),
  ),
  LlmTool(
    name: 'create_goal',
    description: 'Create a goal broken down into a tree of subtasks. Use for '
        'anything too big for one task. Aim for 3-6 subtasks, each with '
        'priority and Pomodoro estimate.',
    schema: _object(
      {
        'title': _string('The goal.'),
        'description': _string('What done looks like.'),
        'due_date': _string('YYYY-MM-DD'),
        'subtasks': _subtaskSchema(),
      },
      ['title', 'subtasks'],
    ),
  ),
  LlmTool(
    name: 'start_pomodoro',
    description: 'Start the focus timer, optionally for a task.',
    schema: _object({'task_id': _string('ID from list_tasks.')}),
  ),
  LlmTool(
    name: 'get_progress',
    description: 'Task completion and focus statistics.',
    schema: _object({}),
  ),
  LlmTool(
    name: 'remember',
    description: 'Save a lasting fact about the user for future chats, such as '
        'working hours, preferences or ongoing projects. Do not save one-off '
        'requests or secrets.',
    schema: _object({'fact': _string('One sentence.')}, ['fact']),
  ),
  LlmTool(
    name: 'forget',
    description: 'Remove a remembered fact that is wrong or outdated.',
    schema: _object({'memory_id': _string('ID in brackets.')}, ['memory_id']),
  ),
];

class _ToolError implements Exception {
  const _ToolError(this.message);
  final String message;
}

/// Runs tool calls against the app's repositories.
class AgentToolbox {
  AgentToolbox({
    required this.tasks,
    required this.pomodoro,
    required this.memory,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final TaskRepository tasks;
  final PomodoroRepository pomodoro;
  final AgentMemory memory;
  final DateTime Function() _now;

  Future<LlmToolResult> run(LlmToolCall call) async {
    try {
      final args = call.arguments;
      final content = switch (call.name) {
        'list_tasks' => await _listTasks(args),
        'create_task' => await _createTask(args),
        'update_task' => await _updateTask(args),
        'delete_task' => await _requestDelete(args),
        'get_schedule' => await _getSchedule(args),
        'plan_day' => await _planDay(args),
        'create_goal' => await _createGoal(args),
        'start_pomodoro' => await _startPomodoro(args),
        'get_progress' => await _progress(),
        'remember' => await _remember(args),
        'forget' => await _forget(args),
        _ => throw _ToolError('Unknown tool "${call.name}".'),
      };
      return LlmToolResult(callId: call.id, name: call.name, content: content);
    } on _ToolError catch (e) {
      return _failure(call, e.message);
    } catch (e) {
      // Malformed arguments must reach the model as an error, not crash.
      return _failure(call, 'Could not run ${call.name}: $e');
    }
  }

  LlmToolResult _failure(LlmToolCall call, String message) => LlmToolResult(
        callId: call.id,
        name: call.name,
        content: 'Error: $message',
        isError: true,
      );

  // ---- Data access ---------------------------------------------------------

  T _unwrap<T>(dynamic either) =>
      (either.fold((Object f) => throw _ToolError('$f'), (T v) => v)) as T;

  /// Every task, including goals and their subtasks.
  Future<List<TaskEntity>> allTasks() async {
    final result = <TaskEntity>[
      ..._unwrap<List<TaskEntity>>(await tasks.getAllTasks()),
    ];
    final queue = <TaskEntity>[
      ..._unwrap<List<TaskEntity>>(await tasks.getAllGoals()),
    ];
    result.addAll(queue);
    final parents = [...result];
    while (parents.isNotEmpty) {
      final children = _unwrap<List<TaskEntity>>(
        await tasks.getChildTasks(parents.removeLast().id),
      );
      parents.addAll(children);
      result.addAll(children);
    }
    final seen = <String>{};
    return [
      for (final t in result)
        if (seen.add(t.id)) t,
    ];
  }

  Future<TaskEntity> _task(Object? id) async {
    if (id is! String || id.isEmpty) throw const _ToolError('task_id missing.');
    return _unwrap<TaskEntity>(await tasks.getTaskById(id));
  }

  // ---- Parsing -------------------------------------------------------------

  static DateTime _date(Object? value) {
    final parsed = value is String ? DateTime.tryParse(value) : null;
    if (parsed == null) {
      throw _ToolError('Invalid date "$value", expected YYYY-MM-DD.');
    }
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  static DateTime _time(DateTime day, Object? value) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch('$value'.trim());
    final hour = int.tryParse(match?.group(1) ?? '');
    final minute = int.tryParse(match?.group(2) ?? '');
    if (hour == null || minute == null || hour > 24 || minute > 59) {
      throw _ToolError('Invalid time "$value", expected HH:mm.');
    }
    return DateTime(day.year, day.month, day.day, hour, minute);
  }

  static Priority _priority(Object? value) => Priority.values.firstWhere(
        (p) => p.name == value,
        orElse: () => Priority.medium,
      );

  static String _day(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
  static String _clock(DateTime d) => DateFormat('HH:mm').format(d);

  Map<String, Object?> _describe(TaskEntity t) => {
        'id': t.id,
        'title': t.title,
        'priority': t.priority.name,
        'status': t.status.name,
        if (t.dueDate != null) 'due': _day(t.dueDate!),
        if (t.scheduledStart != null && t.scheduledEnd != null)
          'scheduled': '${_day(t.scheduledStart!)} '
              '${_clock(t.scheduledStart!)}-${_clock(t.scheduledEnd!)}',
        'pomodoros': t.estimatedPomodoros,
        if (t.parentTaskId != null) 'parent_id': t.parentTaskId,
        if (t.isGoal) 'is_goal': true,
      };

  // ---- Tools ---------------------------------------------------------------

  Future<String> _listTasks(Map<String, dynamic> args) async {
    final query = (args['query'] as String?)?.toLowerCase() ?? '';
    final status = args['status'] as String?;
    final includeDone = args['include_done'] == true || status == 'done';
    final matches = (await allTasks()).where((t) {
      if (status != null && t.status.name != status) return false;
      if (!includeDone && t.status == TaskStatus.done) return false;
      return query.isEmpty ||
          t.title.toLowerCase().contains(query) ||
          (t.description?.toLowerCase().contains(query) ?? false);
    }).toList();
    if (matches.isEmpty) return 'No matching tasks.';
    return jsonEncode([for (final t in matches.take(100)) _describe(t)]);
  }

  TaskEntity _newTask(
    Map<String, dynamic> args, {
    String? parentId,
    bool isGoal = false,
  }) {
    final title = (args['title'] as String?)?.trim() ?? '';
    if (title.isEmpty) throw const _ToolError('A title is required.');
    final due = args['due_date'] == null ? null : _date(args['due_date']);
    final pomodoros =
        ((args['estimated_pomodoros'] as num?)?.toInt() ?? 1).clamp(1, 100);
    DateTime? start;
    if (args['start_time'] != null) {
      final now = _now();
      start = _time(
        due ?? DateTime(now.year, now.month, now.day),
        args['start_time'],
      );
    }
    final now = _now();
    return TaskEntity(
      id: _uuid.v4(),
      title: title,
      description: args['description'] as String?,
      priority: _priority(args['priority']),
      status: TaskStatus.todo,
      dueDate: due,
      scheduledStart: start,
      scheduledEnd: start?.add(Duration(minutes: 30 * pomodoros)),
      estimatedPomodoros: pomodoros,
      parentTaskId: parentId,
      isGoal: isGoal,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<String> _createTask(Map<String, dynamic> args) async {
    final parentId = args['parent_id'] as String?;
    if (parentId != null) await _task(parentId);
    final task = _newTask(args, parentId: parentId);
    _unwrap<TaskEntity>(await tasks.createTask(task));
    return 'Created: ${jsonEncode(_describe(task))}';
  }

  Future<String> _updateTask(Map<String, dynamic> args) async {
    var task = await _task(args['task_id']);
    if (args['title'] case final String title when title.trim().isNotEmpty) {
      task = task.copyWith(title: title.trim());
    }
    if (args['description'] case final String description) {
      task = task.copyWith(description: description);
    }
    if (args['priority'] != null) {
      task = task.copyWith(priority: _priority(args['priority']));
    }
    if (args['status'] case final String status) {
      task = task.copyWith(
        status: TaskStatus.values.firstWhere(
          (s) => s.name == status,
          orElse: () => throw _ToolError('Unknown status "$status".'),
        ),
      );
    }
    if (args['due_date'] case final String due) {
      task = task.copyWith(
        dueDate: due.isEmpty || due == 'none' ? null : _date(due),
      );
    }
    if (args['estimated_pomodoros'] case final num count) {
      task = task.copyWith(estimatedPomodoros: count.toInt().clamp(1, 100));
    }
    if (args['clear_schedule'] == true) {
      task = task.copyWith(scheduledStart: null, scheduledEnd: null);
    }
    task = task.copyWith(updatedAt: _now());
    _unwrap<TaskEntity>(await tasks.updateTask(task));
    return 'Updated: ${jsonEncode(_describe(task))}';
  }

  Future<String> _requestDelete(Map<String, dynamic> args) async {
    final task = await _task(args['task_id']);
    return 'Waiting for the user to confirm deleting "${task.title}". '
        'It has NOT been deleted.';
  }

  /// Performs a confirmed deletion.
  Future<String> delete(String taskId) async {
    final task = await _task(taskId);
    _unwrap<void>(await tasks.deleteTask(taskId));
    return 'Deleted "${task.title}" after the user confirmed.';
  }

  static bool _isOn(TaskEntity t, DateTime day) =>
      t.scheduledStart != null &&
      t.scheduledEnd != null &&
      DateUtilsLite.sameDay(t.scheduledStart!, day);

  Future<String> _getSchedule(Map<String, dynamic> args) async {
    final day = _date(args['date']);
    final all = await allTasks();
    final blocks = all.where((t) => _isOn(t, day)).toList()
      ..sort((a, b) => a.scheduledStart!.compareTo(b.scheduledStart!));
    final due = all.where(
      (t) => t.dueDate != null && DateUtilsLite.sameDay(t.dueDate!, day),
    );
    final config = await _config();
    return jsonEncode({
      'date': _day(day),
      'blocks': [for (final t in blocks) _describe(t)],
      'due': [for (final t in due) _describe(t)],
      'focus_minutes': config.workDuration.inMinutes,
      'break_minutes': config.shortBreakDuration.inMinutes,
    });
  }

  Future<String> _planDay(Map<String, dynamic> args) async {
    final day = _date(args['date']);
    final requested = args['blocks'] as List? ?? const [];
    if (requested.isEmpty) throw const _ToolError('No blocks given.');
    final replace = args['replace_existing'] == true;

    final all = await allTasks();
    final byId = {for (final t in all) t.id: t};

    // Validate everything before writing anything.
    final planned = <TaskEntity>[];
    for (final raw in requested) {
      final block = raw as Map;
      final task = byId[block['task_id']];
      if (task == null) {
        throw _ToolError('No task with ID "${block['task_id']}".');
      }
      if (planned.any((p) => p.id == task.id)) {
        throw _ToolError('"${task.title}" appears twice; use one block.');
      }
      final start = _time(day, block['start']);
      final end = _time(day, block['end']);
      if (!end.isAfter(start)) {
        throw _ToolError('"${task.title}" ends before it starts.');
      }
      planned.add(task.copyWith(scheduledStart: start, scheduledEnd: end));
    }

    final plannedIds = {for (final t in planned) t.id};
    final others =
        all.where((t) => _isOn(t, day) && !plannedIds.contains(t.id)).toList();
    final busy = [...planned, if (!replace) ...others]
      ..sort((a, b) => a.scheduledStart!.compareTo(b.scheduledStart!));
    for (var i = 1; i < busy.length; i++) {
      if (busy[i].scheduledStart!.isBefore(busy[i - 1].scheduledEnd!)) {
        throw _ToolError(
          '"${busy[i].title}" overlaps "${busy[i - 1].title}". '
          'Nothing was written.',
        );
      }
    }

    final now = _now();
    if (replace) {
      for (final t in others) {
        _unwrap<TaskEntity>(
          await tasks.updateTask(
            t.copyWith(
              scheduledStart: null,
              scheduledEnd: null,
              updatedAt: now,
            ),
          ),
        );
      }
    }
    for (final t in planned) {
      _unwrap<TaskEntity>(await tasks.updateTask(t.copyWith(updatedAt: now)));
    }
    return 'Added ${planned.length} block(s) to the calendar on ${_day(day)}.';
  }

  Future<String> _createGoal(Map<String, dynamic> args) async {
    var count = 0;
    final goal = _newTask(args, isGoal: true);

    // Build the whole tree first so bad input leaves no partial goal behind.
    final pending = <TaskEntity>[goal];
    void build(Object? children, String parentId, int depth) {
      for (final raw in (children as List?) ?? const []) {
        final map = Map<String, dynamic>.from(raw as Map);
        final task = _newTask(map, parentId: parentId);
        pending.add(task);
        count++;
        if (count > 60) throw const _ToolError('Too many subtasks (max 60).');
        if (depth < 3) build(map['subtasks'], task.id, depth + 1);
      }
    }

    build(args['subtasks'], goal.id, 1);
    if (count == 0) throw const _ToolError('A goal needs subtasks.');
    for (final task in pending) {
      _unwrap<TaskEntity>(await tasks.createTask(task));
    }
    return 'Created goal "${goal.title}" (${goal.id}) with $count subtask(s).';
  }

  Future<TimerConfig> _config() async => (await pomodoro.getConfig())
      .fold((_) => const TimerConfig(), (config) => config);

  Future<String> _startPomodoro(Map<String, dynamic> args) async {
    final task = args['task_id'] == null ? null : await _task(args['task_id']);
    final minutes = (await _config()).workDuration.inMinutes;
    final suffix = task == null ? '' : ' for "${task.title}"';
    // The chat view model starts the real timer when it sees this result.
    return 'Started a $minutes minute focus session$suffix.';
  }

  Future<String> _progress() async {
    final all = await allTasks();
    final done = all.where((t) => t.status == TaskStatus.done).length;
    final overdue = all.where((t) {
      final now = _now();
      return t.status != TaskStatus.done &&
          t.dueDate != null &&
          t.dueDate!.isBefore(DateTime(now.year, now.month, now.day));
    }).length;
    final stats = (await pomodoro.getStats())
        .fold((_) => const PomodoroStats(), (s) => s);
    return jsonEncode({
      'tasks_total': all.length,
      'tasks_done': done,
      'tasks_overdue': overdue,
      'focus_sessions_today': stats.todaySessions,
      'focus_sessions_total': stats.totalSessions,
      'focus_minutes_total': stats.totalFocusTime.inMinutes,
      'streak_days': stats.currentStreak,
    });
  }

  Future<String> _remember(Map<String, dynamic> args) async {
    final text = (args['fact'] as String?)?.trim() ?? '';
    if (text.isEmpty) throw const _ToolError('Empty fact.');
    final fact = await memory.add(text);
    return 'Remembered [${fact.id}] ${fact.text}';
  }

  Future<String> _forget(Map<String, dynamic> args) async {
    final removed = await memory.remove('${args['memory_id']}');
    if (!removed) throw const _ToolError('No memory with that ID.');
    return 'Forgotten.';
  }
}

/// Keeps this data-layer file free of a Flutter import.
abstract final class DateUtilsLite {
  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
