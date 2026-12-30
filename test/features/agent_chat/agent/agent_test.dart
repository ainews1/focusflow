import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focusflow/core/database/app_database.dart';
import 'package:focusflow/features/agent_chat/data/datasources/agent_memory.dart';
import 'package:focusflow/features/agent_chat/data/datasources/agent_tools.dart';
import 'package:focusflow/features/agent_chat/data/datasources/chat_api_service.dart';
import 'package:focusflow/features/agent_chat/data/datasources/chat_local_datasource.dart';
import 'package:focusflow/features/agent_chat/data/datasources/providers/llm_provider.dart';
import 'package:focusflow/features/agent_chat/data/repositories/chat_repository_impl.dart';
import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';
import 'package:focusflow/features/calendar/data/repositories/calendar_repository_impl.dart';
import 'package:focusflow/features/pomodoro/data/datasources/pomodoro_local_datasource.dart';
import 'package:focusflow/features/pomodoro/data/repositories/pomodoro_repository_impl.dart';
import 'package:focusflow/features/task/data/datasources/task_local_datasource.dart';
import 'package:focusflow/features/task/data/repositories/task_repository_impl.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';

/// Replays scripted model turns and records the history it was given.
class ScriptedApi extends ChatApiService {
  ScriptedApi(this.turns);

  final List<Object> turns;
  final histories = <List<LlmTurn>>[];

  @override
  Stream<LlmEvent> stream({
    required String system,
    required List<LlmTurn> history,
    List<LlmTool> tools = const [],
    int? maxTokens,
  }) async* {
    histories.add(List.of(history));
    final next = turns.removeAt(0);
    if (next is Exception) throw next;
    final turn = next as AssistantTurn;
    if (turn.text.isNotEmpty) yield LlmTextDelta(turn.text);
    yield LlmCompleted(turn);
  }
}

/// Sends one piece of text, then waits for [gate] before finishing.
class GatedApi extends ChatApiService {
  final gate = Completer<void>();

  @override
  Stream<LlmEvent> stream({
    required String system,
    required List<LlmTurn> history,
    List<LlmTool> tools = const [],
    int? maxTokens,
  }) async* {
    yield const LlmTextDelta('Private');
    await gate.future;
    yield const LlmCompleted(AssistantTurn(text: 'Private'));
  }
}

LlmToolCall _call(String name, [Map<String, dynamic> args = const {}]) =>
    LlmToolCall(id: 'id-$name', name: name, arguments: args);

void main() {
  late AppDatabase db;
  late TaskRepositoryImpl tasks;
  late AgentToolbox toolbox;
  late AgentMemory memory;
  late PomodoroRepositoryImpl pomodoro;
  final now = DateTime(2026, 4, 15, 10);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tasks = TaskRepositoryImpl(taskDao: TaskDao(db));
    pomodoro = PomodoroRepositoryImpl(pomodoroDao: PomodoroDao(db));
    memory = AgentMemory(await SharedPreferences.getInstance());
    toolbox = AgentToolbox(
      tasks: tasks,
      pomodoro: pomodoro,
      memory: memory,
      clock: () => now,
    );
  });

  tearDown(() => db.close());

  Future<List<TaskEntity>> all() => toolbox.allTasks();

  Future<String> addTask(String title) async {
    await toolbox.run(_call('create_task', {'title': title}));
    return (await all()).firstWhere((t) => t.title == title).id;
  }

  test('a reply still running does not come back after clearing', () async {
    final api = GatedApi();
    final chatDao = ChatDao(db);
    final repo = ChatRepositoryImpl(
      chatApiService: api,
      taskRepository: tasks,
      pomodoroRepository: pomodoro,
      memory: memory,
      chatDao: chatDao,
    );
    final started = Completer<void>();
    final sub = repo.sendMessage('Hello').listen((m) {
      if (m.isStreaming && !started.isCompleted) started.complete();
    });
    await started.future;

    unawaited(sub.cancel());
    await repo.clearHistory();
    api.gate.complete();
    await pumpEventQueue();

    expect(await chatDao.getMessageCount(), 0);
  });

  group('tools', () {
    test('listed tasks carry IDs that update_task accepts', () async {
      await toolbox.run(_call('create_task', {'title': 'Mix'}));
      final listed = await toolbox.run(_call('list_tasks'));
      final id =
          ((jsonDecode(listed.content) as List).first as Map)['id'] as String;

      final result = await toolbox.run(
        _call('update_task', {'task_id': id, 'status': 'done'}),
      );

      expect(result.isError, isFalse);
      expect((await all()).single.status, TaskStatus.done);
    });

    test('plan_day writes calendar blocks', () async {
      final a = await addTask('A');
      final b = await addTask('B');

      final result = await toolbox.run(
        _call('plan_day', {
          'date': '2026-04-15',
          'blocks': [
            {'task_id': a, 'start': '11:00', 'end': '12:00'},
            {'task_id': b, 'start': '12:15', 'end': '13:00'},
          ],
        }),
      );

      expect(result.isError, isFalse, reason: result.content);
      final planned = (await all()).firstWhere((t) => t.id == b);
      expect(planned.scheduledStart, DateTime(2026, 4, 15, 12, 15));
      expect(planned.scheduledEnd, DateTime(2026, 4, 15, 13));
    });

    test('planned goal steps show in the calendar and on today', () async {
      final today = DateTime.now();
      final day = today.toIso8601String().substring(0, 10);
      await toolbox.run(
        _call('create_goal', {
          'title': 'Goal',
          'subtasks': [
            {'title': 'Step'},
            {'title': 'Later'},
          ],
        }),
      );
      final step = (await all()).singleWhere((t) => t.title == 'Step');

      await toolbox.run(
        _call('plan_day', {
          'date': day,
          'blocks': [
            {'task_id': step.id, 'start': '11:00', 'end': '12:00'},
          ],
        }),
      );

      final blocks = (await CalendarRepositoryImpl(taskDao: TaskDao(db))
              .getTimeBlocksForDate(today))
          .getOrElse((_) => []);
      expect(blocks.map((b) => b.title), ['Step']);
      final listed = (await tasks.getAllTasks()).getOrElse((_) => []);
      expect(listed.map((t) => t.title), ['Step']);
    });

    test('plan_day writes nothing when blocks overlap', () async {
      final a = await addTask('A');
      final b = await addTask('B');

      final result = await toolbox.run(
        _call('plan_day', {
          'date': '2026-04-15',
          'blocks': [
            {'task_id': a, 'start': '11:00', 'end': '12:00'},
            {'task_id': b, 'start': '11:30', 'end': '12:30'},
          ],
        }),
      );

      expect(result.isError, isTrue);
      expect((await all()).any((t) => t.scheduledStart != null), isFalse);
    });

    test('create_goal builds a tree', () async {
      final result = await toolbox.run(
        _call('create_goal', {
          'title': 'Release EP',
          'subtasks': [
            {
              'title': 'Mix',
              'subtasks': [
                {'title': 'Balance drums', 'estimated_pomodoros': 3},
              ],
            },
            {'title': 'Master'},
          ],
        }),
      );

      expect(result.isError, isFalse, reason: result.content);
      final everything = await all();
      expect(everything, hasLength(4));
      final goal = everything.singleWhere((t) => t.isGoal);
      final mix = everything.singleWhere((t) => t.title == 'Mix');
      expect(mix.parentTaskId, goal.id);
      expect(
        everything.singleWhere((t) => t.title == 'Balance drums').parentTaskId,
        mix.id,
      );
    });

    test('a bad subtask leaves no partial goal', () async {
      final result = await toolbox.run(
        _call('create_goal', {
          'title': 'G',
          'subtasks': [
            {'title': 'ok'},
            {'title': ''},
          ],
        }),
      );

      expect(result.isError, isTrue);
      expect(await all(), isEmpty);
    });

    test('delete_task only asks', () async {
      final id = await addTask('Keep me');

      await toolbox.run(_call('delete_task', {'task_id': id}));

      expect(await all(), hasLength(1));
    });

    test('malformed arguments come back as errors', () async {
      final result = await toolbox.run(
        _call('create_task', {'title': 'x', 'estimated_pomodoros': 'two'}),
      );

      expect(result.isError, isTrue);
    });

    test('remembered facts reach the system prompt', () async {
      await toolbox.run(_call('remember', {'fact': 'Prefers mornings.'}));

      final prompt = ChatRepositoryImpl.buildSystemPrompt(now, memory.facts);

      expect(prompt, contains('Prefers mornings.'));
      expect(prompt, contains('Wednesday, 2026-04-15 10:00'));
    });
  });

  group('agent loop', () {
    ChatRepositoryImpl repository(ScriptedApi api) => ChatRepositoryImpl(
          chatApiService: api,
          taskRepository: tasks,
          pomodoroRepository: pomodoro,
          memory: memory,
          chatDao: ChatDao(db),
        );

    test('runs every tool call of a turn and persists the chat', () async {
      final api = ScriptedApi([
        AssistantTurn(
          text: 'On it.',
          toolCalls: [
            _call('create_task', {'title': 'One'}),
            const LlmToolCall(
              id: 'second',
              name: 'create_task',
              arguments: {'title': 'Two'},
            ),
          ],
        ),
        const AssistantTurn(text: 'Added both.'),
      ]);

      await repository(api).sendMessage('add One and Two').toList();

      expect(await all(), hasLength(2));
      final results = api.histories.last.last as ToolResultsTurn;
      expect(results.results, hasLength(2));

      // A fresh repository reads the same conversation back.
      final stored = (await repository(api).getHistory())
          .getOrElse((_) => <ChatMessage>[]);
      expect(stored.map((m) => m.functionCall?.name ?? m.content), [
        'add One and Two',
        'On it.',
        'create_task',
        'create_task',
        'Added both.',
      ]);
    });

    test('retry after a failure does not repeat finished actions', () async {
      final api = ScriptedApi([
        AssistantTurn(
          toolCalls: [
            _call('create_task', {'title': 'Once'}),
          ],
        ),
        const LlmException('network down'),
        const AssistantTurn(text: 'Done.'),
      ]);
      final repo = repository(api);

      await expectLater(
        repo.sendMessage('add Once').toList(),
        throwsA(isA<LlmException>()),
      );
      await repo.retry().toList();

      expect(await all(), hasLength(1));
      expect(api.histories.last.last, isA<UserTurn>());
      expect(
        api.histories.last.whereType<ToolResultsTurn>(),
        hasLength(1),
      );
    });

    test('a confirmed delete removes the task', () async {
      final id = await addTask('Old');
      final api = ScriptedApi([
        AssistantTurn(
          toolCalls: [
            _call('delete_task', {'task_id': id}),
          ],
        ),
        const AssistantTurn(text: 'Please confirm.'),
      ]);
      final repo = repository(api);
      final messages = await repo.sendMessage('delete Old').toList();
      final action = messages.lastWhere((m) => m.functionCall != null);

      final result = await repo.confirmDelete(action.id);

      expect(await all(), isEmpty);
      expect(
        result.getOrElse((_) => action).functionResult,
        startsWith('Deleted'),
      );
    });

    test('long history is trimmed to start on a user message', () {
      final history = ChatRepositoryImpl.buildHistory([
        for (var i = 0; i < 61; i++)
          ChatMessage(
            id: '$i',
            role: i.isEven ? ChatRole.user : ChatRole.assistant,
            content: '$i',
            createdAt: now,
          ),
      ]);

      expect(history.first, isA<UserTurn>());
      expect(history.length, lessThanOrEqualTo(40));
      expect((history.last as UserTurn).text, '60');
    });
  });

  test('editing a task keeps subtasks and never wipes them', () async {
    final base = TaskEntity(
      id: 'p',
      title: 'Parent',
      priority: Priority.medium,
      status: TaskStatus.todo,
      createdAt: now,
      updatedAt: now,
    );
    await tasks.createTask(
      base.copyWith(
        subtasks: [base.copyWith(id: 'c', title: 'Child')],
      ),
    );

    // A caller that holds the task without its subtasks.
    await tasks.updateTask(base.copyWith(title: 'Renamed'));

    final loaded = (await tasks.getTaskById('p')).getOrElse((_) => base);
    expect(loaded.title, 'Renamed');
    expect(loaded.subtasks.single.title, 'Child');
  });
}
