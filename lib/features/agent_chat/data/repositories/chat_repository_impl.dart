import 'dart:async';
import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/core/utils/typedefs.dart';
import 'package:focusflow/features/agent_chat/data/datasources/agent_tools.dart';
import 'package:focusflow/features/agent_chat/data/datasources/chat_api_service.dart';
import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';
import 'package:focusflow/features/agent_chat/domain/repositories/chat_repository.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/domain/repositories/task_repository.dart';

const _uuid = Uuid();

@LazySingleton(as: ChatRepository)
class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl({
    required this.chatApiService,
    required this.taskRepository,
  });

  final ChatApiService chatApiService;
  final TaskRepository taskRepository;

  /// In-memory conversation history sent to the API on each turn.
  final List<ChatMessage> _history = [];

  // ---------------------------------------------------------------------------
  // sendMessage
  // ---------------------------------------------------------------------------

  @override
  Stream<ChatMessage> sendMessage(String message) async* {
    // 1. Append user message.
    final userMsg = ChatMessage(
      id: _uuid.v4(),
      role: ChatRole.user,
      content: message,
      createdAt: DateTime.now(),
    );
    _history.add(userMsg);
    yield userMsg;

    // 2. Stream assistant response (may loop if tool calls occur).
    yield* _streamAssistantResponse();
  }

  Stream<ChatMessage> _streamAssistantResponse() async* {
    final assistantId = _uuid.v4();
    final contentBuffer = StringBuffer();
    AgentFunctionCall? pendingToolCall;

    await for (final delta in chatApiService.sendMessage(
      _history,
      agentToolDefinitions,
    )) {
      if (delta.startsWith('__TOOL_USE__')) {
        // Parse the tool use payload.
        final json =
            jsonDecode(delta.substring('__TOOL_USE__'.length))
                as Map<String, dynamic>;
        pendingToolCall = AgentFunctionCall(
          name: json['name'] as String,
          arguments: (json['input'] as Map<String, dynamic>?) ??
              <String, dynamic>{},
        );
        final toolCallId = json['id'] as String? ?? _uuid.v4();

        // Emit intermediate text accumulated so far (if any).
        if (contentBuffer.isNotEmpty) {
          final textMsg = ChatMessage(
            id: assistantId,
            role: ChatRole.assistant,
            content: contentBuffer.toString(),
            createdAt: DateTime.now(),
          );
          _history.add(textMsg);
          yield textMsg;
          contentBuffer.clear();
        }

        // Record tool_use in history so the API sees it on next turn.
        final toolUseMsg = ChatMessage(
          id: toolCallId,
          role: ChatRole.assistant,
          content: '',
          functionCall: pendingToolCall,
          createdAt: DateTime.now(),
        );
        _history.add(toolUseMsg);
        yield toolUseMsg;

        // Execute the action locally.
        final action = _parseAction(pendingToolCall);
        final resultEither = await executeAction(action);
        final resultText = resultEither.fold(
          (failure) => 'Error: $failure',
          (value) => value,
        );

        // Record tool_result in history.
        final toolResultMsg = ChatMessage(
          id: toolCallId,
          role: ChatRole.user,
          content: '',
          functionResult: resultText,
          createdAt: DateTime.now(),
        );
        _history.add(toolResultMsg);

        // Continue the conversation so the model can incorporate the result.
        yield* _streamAssistantResponse();
        return;
      }

      // Normal text delta — accumulate and emit streaming update.
      contentBuffer.write(delta);
      yield ChatMessage(
        id: assistantId,
        role: ChatRole.assistant,
        content: contentBuffer.toString(),
        isStreaming: true,
        createdAt: DateTime.now(),
      );
    }

    // Finalise assistant message.
    if (contentBuffer.isNotEmpty) {
      final finalMsg = ChatMessage(
        id: assistantId,
        role: ChatRole.assistant,
        content: contentBuffer.toString(),
        createdAt: DateTime.now(),
      );
      _history.add(finalMsg);
      yield finalMsg;
    }
  }

  // ---------------------------------------------------------------------------
  // executeAction
  // ---------------------------------------------------------------------------

  @override
  ResultFuture<String> executeAction(AgentAction action) async {
    try {
      return switch (action) {
        CreateTaskAction(:final title, :final priority, :final dueDate) =>
          _handleCreateTask(title, priority, dueDate),
        UpdateTaskAction(:final taskId, :final updates) =>
          _handleUpdateTask(taskId, updates),
        DeleteTaskAction(:final taskId) => _handleDeleteTask(taskId),
        QueryTasksAction(:final filter) => _handleQueryTasks(filter),
        GetScheduleAction(:final date) => _handleGetSchedule(date),
        StartPomodoroAction(:final taskId) => _handleStartPomodoro(taskId),
        SuggestTimeBlocksAction() => _handleSuggestTimeBlocks(),
        SummarizeProgressAction(:final period) =>
          _handleSummarizeProgress(period),
      };
    } catch (e, st) {
      return Left(
        Failure.unexpected(message: e.toString(), error: e, stackTrace: st),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Action handlers
  // ---------------------------------------------------------------------------

  Future<Either<Failure, String>> _handleCreateTask(
    String title,
    String? priority,
    DateTime? dueDate,
  ) async {
    final priorityEnum = _parsePriority(priority);
    final task = TaskEntity(
      id: _uuid.v4(),
      title: title,
      priority: priorityEnum,
      status: TaskStatus.todo,
      dueDate: dueDate,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final result = await taskRepository.createTask(task);
    return result.map(
      (created) => 'Created task "${created.title}" (${created.id}).',
    );
  }

  Future<Either<Failure, String>> _handleUpdateTask(
    String taskId,
    Map<String, dynamic> updates,
  ) async {
    final existing = await taskRepository.getTaskById(taskId);
    return existing.fold(
      Left.new,
      (task) async {
        var updated = task;
        if (updates.containsKey('title')) {
          updated = updated.copyWith(title: updates['title'] as String);
        }
        if (updates.containsKey('description')) {
          updated =
              updated.copyWith(description: updates['description'] as String?);
        }
        if (updates.containsKey('priority')) {
          updated = updated.copyWith(
            priority: _parsePriority(updates['priority'] as String?),
          );
        }
        if (updates.containsKey('status')) {
          updated = updated.copyWith(
            status: _parseStatus(updates['status'] as String?),
          );
        }
        updated = updated.copyWith(updatedAt: DateTime.now());
        final result = await taskRepository.updateTask(updated);
        return result.map(
          (t) => 'Updated task "${t.title}" (${t.id}).',
        );
      },
    );
  }

  Future<Either<Failure, String>> _handleDeleteTask(String taskId) async {
    final result = await taskRepository.deleteTask(taskId);
    return result.map((_) => 'Deleted task $taskId.');
  }

  Future<Either<Failure, String>> _handleQueryTasks(String? filter) async {
    final result = filter != null && filter.isNotEmpty
        ? await taskRepository.searchTasks(filter)
        : await taskRepository.getAllTasks();
    return result.map((tasks) {
      if (tasks.isEmpty) return 'No tasks found.';
      final lines = tasks
          .map((t) => '- [${t.status.name}] ${t.title} (${t.priority.name})')
          .join('\n');
      return 'Found ${tasks.length} task(s):\n$lines';
    });
  }

  Future<Either<Failure, String>> _handleGetSchedule(DateTime date) async {
    final result = await taskRepository.getTasksByDate(date);
    return result.map((tasks) {
      if (tasks.isEmpty) return 'No tasks scheduled for ${date.toIso8601String().split('T').first}.';
      final lines = tasks
          .map((t) => '- ${t.title} (${t.priority.name}, ${t.status.name})')
          .join('\n');
      return 'Schedule for ${date.toIso8601String().split('T').first}:\n$lines';
    });
  }

  Future<Either<Failure, String>> _handleStartPomodoro(String? taskId) async {
    // Pomodoro start is handled at the presentation layer via the timer.
    // Return a confirmation so the LLM can inform the user.
    final suffix = taskId != null ? ' linked to task $taskId' : '';
    return Right('Pomodoro session started$suffix. Focus for 25 minutes!');
  }

  Future<Either<Failure, String>> _handleSuggestTimeBlocks() async {
    final result = await taskRepository.getAllTasks();
    return result.map((tasks) {
      final pending =
          tasks.where((t) => t.status != TaskStatus.done).toList();
      if (pending.isEmpty) {
        return 'All tasks are done! No time blocks needed.';
      }
      pending.sort((a, b) => b.priority.index.compareTo(a.priority.index));
      final suggestions = <String>[];
      var hour = 9;
      for (final task in pending.take(6)) {
        final end = hour + task.estimatedPomodoros;
        suggestions.add(
          '- ${hour.toString().padLeft(2, '0')}:00–'
          '${end.toString().padLeft(2, '0')}:00 → ${task.title}',
        );
        hour = end;
      }
      return 'Suggested time blocks:\n${suggestions.join('\n')}';
    });
  }

  Future<Either<Failure, String>> _handleSummarizeProgress(
    String period,
  ) async {
    final result = await taskRepository.getAllTasks();
    return result.map((tasks) {
      final done = tasks.where((t) => t.status == TaskStatus.done).length;
      final total = tasks.length;
      return 'Progress ($period): $done / $total tasks completed '
          '(${total > 0 ? (done * 100 ~/ total) : 0}%).';
    });
  }

  // ---------------------------------------------------------------------------
  // History
  // ---------------------------------------------------------------------------

  @override
  ResultFuture<List<ChatMessage>> getHistory() async {
    return Right(List.unmodifiable(_history));
  }

  @override
  ResultVoid clearHistory() async {
    _history.clear();
    return const Right(null);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  AgentAction _parseAction(AgentFunctionCall call) {
    final args = call.arguments;
    return switch (call.name) {
      'create_task' => AgentAction.createTask(
          title: args['title'] as String? ?? 'Untitled',
          priority: args['priority'] as String?,
          dueDate: args['due_date'] != null
              ? DateTime.tryParse(args['due_date'] as String)
              : null,
        ),
      'update_task' => AgentAction.updateTask(
          taskId: args['task_id'] as String? ?? '',
          updates: Map<String, dynamic>.from(args)..remove('task_id'),
        ),
      'delete_task' => AgentAction.deleteTask(
          taskId: args['task_id'] as String? ?? '',
        ),
      'search_tasks' => AgentAction.queryTasks(
          filter: args['query'] as String?,
        ),
      'get_tasks_for_date' => AgentAction.getSchedule(
          date: DateTime.tryParse(args['date'] as String? ?? '') ??
              DateTime.now(),
        ),
      'start_pomodoro' => AgentAction.startPomodoro(
          taskId: args['task_id'] as String?,
        ),
      'get_daily_summary' => const AgentAction.summarizeProgress(
          period: 'today',
        ),
      'suggest_schedule' => const AgentAction.suggestTimeBlocks(),
      _ => AgentAction.queryTasks(filter: call.name),
    };
  }

  Priority _parsePriority(String? value) {
    return switch (value?.toLowerCase()) {
      'low' => Priority.low,
      'high' => Priority.high,
      'critical' => Priority.critical,
      _ => Priority.medium,
    };
  }

  TaskStatus _parseStatus(String? value) {
    return switch (value?.toLowerCase()) {
      'inprogress' || 'in_progress' => TaskStatus.inProgress,
      'done' => TaskStatus.done,
      _ => TaskStatus.todo,
    };
  }
}
