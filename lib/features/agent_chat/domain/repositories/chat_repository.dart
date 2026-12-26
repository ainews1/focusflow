import 'package:focusflow/core/utils/typedefs.dart';
import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';

/// Contract for the agent chat data layer.
abstract interface class ChatRepository {
  /// Send a user [message]. Emits the user message, streaming assistant text,
  /// and one message per tool call (updated once the tool has run).
  Stream<ChatMessage> sendMessage(String message);

  /// Continue after an error without repeating actions that already ran.
  Stream<ChatMessage> retry();

  /// The persisted conversation, oldest first.
  ResultFuture<List<ChatMessage>> getHistory();

  ResultVoid clearHistory();

  /// Carry out a deletion the agent asked for, after the user approved it.
  ResultFuture<ChatMessage> confirmDelete(String messageId);
}
