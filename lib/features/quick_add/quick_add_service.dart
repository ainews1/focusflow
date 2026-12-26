import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import 'package:focusflow/features/agent_chat/data/datasources/agent_tools.dart';
import 'package:focusflow/features/agent_chat/data/datasources/chat_api_service.dart';
import 'package:focusflow/features/agent_chat/data/datasources/providers/llm_provider.dart';
import 'package:focusflow/features/quick_add/quick_add_parser.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/domain/repositories/task_repository.dart';

/// Turns a sentence into a task, using the AI when a provider is configured
/// and a local parser otherwise.
class QuickAddService {
  QuickAddService(this._api, this._tasks);

  final ChatApiService _api;
  final TaskRepository _tasks;

  Future<({TaskDraft draft, bool usedAi})> parse(String input) async {
    final now = DateTime.now();
    try {
      if (await _api.hasApiKey()) {
        final draft =
            await _parseWithAi(input, now).timeout(const Duration(seconds: 25));
        if (draft != null) return (draft: draft, usedAi: true);
      }
    } catch (_) {
      // Offline, bad key, model error: the local parser still works.
    }
    return (draft: parseQuickAdd(input, now), usedAi: false);
  }

  Future<TaskDraft?> _parseWithAi(String input, DateTime now) async {
    final events = _api.stream(
      system: 'Turn the user text into exactly one create_task call. '
          'Now: ${DateFormat('EEEE, yyyy-MM-dd HH:mm').format(now)}. '
          'Keep the title in the language of the text and strip the date, '
          'time and priority words from it. Only set fields the text implies.',
      history: [UserTurn(input)],
      tools: [agentTools.firstWhere((t) => t.name == 'create_task')],
    );
    await for (final event in events) {
      if (event is LlmCompleted && event.turn.toolCalls.isNotEmpty) {
        final draft = TaskDraft.fromArguments(
          event.turn.toolCalls.first.arguments,
          now,
        );
        return draft.title.isEmpty ? null : draft;
      }
    }
    return null;
  }

  /// Saves the draft; returns false if the database rejected it.
  Future<bool> save(TaskDraft draft) async {
    final now = DateTime.now();
    final result = await _tasks.createTask(
      TaskEntity(
        id: const Uuid().v4(),
        title: draft.title,
        description: draft.description,
        priority: draft.priority,
        status: TaskStatus.todo,
        dueDate: draft.dueDate,
        scheduledStart: draft.start,
        scheduledEnd: draft.start?.add(Duration(minutes: 30 * draft.pomodoros)),
        estimatedPomodoros: draft.pomodoros,
        createdAt: now,
        updatedAt: now,
      ),
    );
    return result.isRight();
  }
}
