import 'package:focusflow/core/utils/typedefs.dart';
import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';

/// Contract for the agent chat data layer.
abstract interface class ChatRepository {
  /// Send a user [message] and receive a stream of assistant chat messages
  /// (including intermediate streaming updates and tool-call results).
  Stream<ChatMessage> sendMessage(String message);

  /// Execute a parsed [AgentAction] against the appropriate domain
  /// repositories and return a human-readable result string.
  ResultFuture<String> executeAction(AgentAction action);

  /// Retrieve the full in-memory chat history.
  ResultFuture<List<ChatMessage>> getHistory();

  /// Clear all stored chat messages.
  ResultVoid clearHistory();
}
