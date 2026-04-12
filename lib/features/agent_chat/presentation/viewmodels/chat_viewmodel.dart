import 'dart:async';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';
import 'package:focusflow/features/agent_chat/domain/repositories/chat_repository.dart';
import 'package:focusflow/features/agent_chat/presentation/states/chat_state.dart';

part 'chat_viewmodel.g.dart';

@Riverpod(dependencies: [chatRepository])
class ChatViewmodel extends _$ChatViewmodel {
  late final ChatRepository _chatRepository;
  StreamSubscription<ChatMessage>? _streamSubscription;

  @override
  ChatState build() {
    _chatRepository = ref.watch(chatRepositoryProvider);

    ref.onDispose(() {
      _streamSubscription?.cancel();
    });

    return const ChatState.initial();
  }

  /// Send a new user message and process the streaming response.
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Cancel any previous in-flight stream.
    await _streamSubscription?.cancel();

    final currentMessages = _currentMessages;

    state = ChatState.loaded(
      messages: currentMessages,
      isTyping: true,
    );

    // Track whether we are still waiting for the assistant to respond.
    var waitingForAssistant = true;
    var hasErrored = false;

    try {
      final stream = _chatRepository.sendMessage(text.trim());

      _streamSubscription = stream.listen(
        (message) {
          final messages = List<ChatMessage>.from(_currentMessages);

          // Replace the last assistant message if it's a streaming update of
          // the same id, otherwise append.
          final existingIdx = messages.indexWhere((m) => m.id == message.id);
          if (existingIdx != -1) {
            messages[existingIdx] = message;
          } else {
            messages.add(message);
          }

          // Keep isTyping true while we haven't received a final assistant
          // message yet. User messages emitted by the stream should not flip
          // the typing indicator off.
          if (message.role == ChatRole.assistant && !message.isStreaming) {
            waitingForAssistant = false;
          }

          state = ChatState.loaded(
            messages: messages,
            isTyping: message.isStreaming || waitingForAssistant,
          );
        },
        onError: (Object error) {
          hasErrored = true;
          state = ChatState.error(
            message: _formatError(error),
            messages: _currentMessages,
          );
        },
        onDone: () {
          // Do not overwrite error state — onDone fires after onError when
          // an async* generator throws.
          if (!hasErrored) {
            state = ChatState.loaded(
              messages: _currentMessages,
              isTyping: false,
            );
          }
        },
      );
    } catch (e) {
      state = ChatState.error(
        message: _formatError(e),
        messages: _currentMessages,
      );
    }
  }

  /// Retry the last user message.
  Future<void> retry() async {
    final messages = _currentMessages;
    if (messages.isEmpty) return;

    // Find the last user message.
    final lastUserMsg = messages.lastWhere(
      (m) => m.role == ChatRole.user && m.functionResult == null,
      orElse: () => messages.last,
    );

    if (lastUserMsg.role == ChatRole.user) {
      // Remove the failed assistant response and the last user message from
      // the repository history so the retry starts clean.
      await _chatRepository.clearHistory();

      // Keep only messages up to (but not including) the last user message.
      final lastUserIdx = messages.lastIndexWhere(
        (m) => m.id == lastUserMsg.id,
      );
      final retained = lastUserIdx > 0
          ? messages.sublist(0, lastUserIdx)
          : <ChatMessage>[];

      state = ChatState.loaded(messages: retained, isTyping: false);

      await sendMessage(lastUserMsg.content);
    }
  }

  /// Clear all conversation history.
  Future<void> clearHistory() async {
    await _streamSubscription?.cancel();
    await _chatRepository.clearHistory();
    state = const ChatState.initial();
  }

  /// Helper to extract the current message list from any state variant.
  List<ChatMessage> get _currentMessages {
    return switch (state) {
      ChatLoaded(:final messages) => List<ChatMessage>.from(messages),
      ChatError(:final messages) => List<ChatMessage>.from(messages),
      _ => <ChatMessage>[],
    };
  }

  /// Format errors into user-friendly messages.
  String _formatError(Object error) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return 'Request timed out. Please check your connection and try again.';
      }
      if (error.type == DioExceptionType.connectionError) {
        return 'Could not connect to the server. Please check your internet '
            'connection.';
      }
      if (statusCode == 401) {
        return 'Invalid API key. Please check your key in LLM Settings.';
      }
      if (statusCode == 429) {
        return 'Rate limit exceeded. Please wait a moment and try again.';
      }
      if (statusCode == 400) {
        return 'Bad request. The API rejected the message. '
            'Try clearing the chat and starting fresh.';
      }
      if (statusCode != null && statusCode >= 500) {
        return 'Server error ($statusCode). The provider may be experiencing '
            'issues. Try again later.';
      }
      return 'Network error: ${error.message ?? error.type.name}';
    }
    final msg = error.toString();
    // Strip "Exception: " prefix for cleaner display.
    if (msg.startsWith('Exception: ')) return msg.substring(11);
    return msg;
  }
}

@riverpod
ChatRepository chatRepository(Ref ref) => getIt<ChatRepository>();
