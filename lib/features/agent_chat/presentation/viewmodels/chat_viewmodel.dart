import 'dart:async';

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

    final stream = _chatRepository.sendMessage(text.trim());

    _streamSubscription = stream.listen(
      (message) {
        final messages = List<ChatMessage>.from(_currentMessages);

        // Replace the last assistant message if it's a streaming update of the
        // same id, otherwise append.
        final existingIdx =
            messages.indexWhere((m) => m.id == message.id);
        if (existingIdx != -1) {
          messages[existingIdx] = message;
        } else {
          messages.add(message);
        }

        state = ChatState.loaded(
          messages: messages,
          isTyping: message.isStreaming,
        );
      },
      onError: (Object error) {
        state = ChatState.error(
          message: error.toString(),
          messages: _currentMessages,
        );
      },
      onDone: () {
        state = ChatState.loaded(
          messages: _currentMessages,
          isTyping: false,
        );
      },
    );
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
}

@riverpod
ChatRepository chatRepository(Ref ref) => getIt<ChatRepository>();
