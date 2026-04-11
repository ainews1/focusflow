import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_entity.freezed.dart';
part 'chat_entity.g.dart';

enum ChatRole { user, assistant, system }

@freezed
abstract class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    required String id,
    required ChatRole role,
    required String content,
    AgentFunctionCall? functionCall,
    String? functionResult,
    @Default(false) bool isStreaming,
    required DateTime createdAt,
  }) = _ChatMessage;

  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageFromJson(json);
}

@freezed
abstract class AgentFunctionCall with _$AgentFunctionCall {
  const factory AgentFunctionCall({
    required String name,
    required Map<String, dynamic> arguments,
  }) = _AgentFunctionCall;

  factory AgentFunctionCall.fromJson(Map<String, dynamic> json) =>
      _$AgentFunctionCallFromJson(json);
}

@freezed
sealed class AgentAction with _$AgentAction {
  const factory AgentAction.createTask({
    required String title,
    String? priority,
    DateTime? dueDate,
  }) = CreateTaskAction;

  const factory AgentAction.updateTask({
    required String taskId,
    required Map<String, dynamic> updates,
  }) = UpdateTaskAction;

  const factory AgentAction.deleteTask({
    required String taskId,
  }) = DeleteTaskAction;

  const factory AgentAction.queryTasks({
    String? filter,
  }) = QueryTasksAction;

  const factory AgentAction.getSchedule({
    required DateTime date,
  }) = GetScheduleAction;

  const factory AgentAction.startPomodoro({
    String? taskId,
  }) = StartPomodoroAction;

  const factory AgentAction.suggestTimeBlocks() = SuggestTimeBlocksAction;

  const factory AgentAction.summarizeProgress({
    required String period,
  }) = SummarizeProgressAction;
}
