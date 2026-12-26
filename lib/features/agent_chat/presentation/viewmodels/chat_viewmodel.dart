import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';
import 'package:focusflow/features/agent_chat/domain/repositories/chat_repository.dart';
import 'package:focusflow/features/agent_chat/presentation/states/chat_state.dart';
import 'package:focusflow/features/pomodoro/presentation/viewmodels/pomodoro_viewmodel.dart';

part 'chat_viewmodel.g.dart';

// Kept alive so a reply keeps running while the user is on another tab.
@Riverpod(keepAlive: true, dependencies: [chatRepository])
class ChatViewmodel extends _$ChatViewmodel {
  late final ChatRepository _chatRepository;
  StreamSubscription<ChatMessage>? _streamSubscription;
  Future<void>? _history;

  @override
  ChatState build() {
    _chatRepository = ref.watch(chatRepositoryProvider);
    ref.onDispose(() => _streamSubscription?.cancel());
    _history = _loadHistory();
    return const ChatState.initial();
  }

  Future<void> _loadHistory() async {
    try {
      final result = await _chatRepository.getHistory();
      result.fold((_) {}, (messages) {
        if (ref.mounted && state is ChatInitial && messages.isNotEmpty) {
          state = ChatState.loaded(messages: messages);
        }
      });
    } catch (_) {
      // Starting with an empty chat is better than failing to open it.
    }
  }

  /// Send a new user message and process the streaming response.
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    // A prompt sent from another screen must not hide the saved conversation.
    await _history;
    _listen(() => _chatRepository.sendMessage(text.trim()));
  }

  /// Carry on after an error.
  Future<void> retry() async {
    await _history;
    if (_currentMessages.isEmpty) return;
    _listen(_chatRepository.retry);
  }

  /// Stop the reply that is being generated.
  void stop() {
    _cancel();
    state = ChatState.loaded(messages: _settled(_currentMessages));
  }

  /// Delete a task the agent asked about, now that the user approved it.
  Future<void> confirmDelete(String messageId) async {
    final result = await _chatRepository.confirmDelete(messageId);
    result.fold(
      (failure) => state = ChatState.error(
        message: currentL10n.taskDeleteFailed,
        messages: _currentMessages,
      ),
      (updated) => state = ChatState.loaded(
        messages: [
          for (final m in _currentMessages) m.id == updated.id ? updated : m,
        ],
      ),
    );
  }

  /// Clear all conversation history.
  Future<void> clearHistory() async {
    _cancel();
    await _chatRepository.clearHistory();
    state = const ChatState.initial();
  }

  // Not awaited: an async generator only finishes cancelling at its next
  // yield, which can be a whole network round trip away.
  void _cancel() {
    unawaited(_streamSubscription?.cancel());
    _streamSubscription = null;
  }

  void _listen(Stream<ChatMessage> Function() open) {
    _cancel();
    state = ChatState.loaded(messages: _currentMessages, isTyping: true);
    var hasErrored = false;

    void fail(Object error) {
      hasErrored = true;
      state = ChatState.error(
        message: _formatError(error),
        messages: _settled(_currentMessages),
      );
    }

    try {
      _streamSubscription = open().listen(
        (message) {
          final messages = _currentMessages;
          final index = messages.indexWhere((m) => m.id == message.id);
          if (index == -1) {
            messages.add(message);
          } else {
            messages[index] = message;
          }
          state = ChatState.loaded(messages: messages, isTyping: true);
          _applySideEffects(message);
        },
        onError: fail,
        onDone: () {
          // onDone also fires after onError; keep the error visible.
          if (!hasErrored) {
            state = ChatState.loaded(messages: _currentMessages);
          }
        },
      );
    } catch (e) {
      fail(e);
    }
  }

  /// Actions that need the running UI rather than the database.
  void _applySideEffects(ChatMessage message) {
    final call = message.functionCall;
    final result = message.functionResult;
    if (call == null || result == null || result.startsWith('Error:')) return;
    if (call.name == 'start_pomodoro') {
      unawaited(
        ref
            .read(pomodoroViewModelProvider.notifier)
            .startFor(call.arguments['task_id'] as String?),
      );
    }
  }

  List<ChatMessage> _settled(List<ChatMessage> messages) => [
        for (final m in messages)
          m.isStreaming ? m.copyWith(isStreaming: false) : m,
      ];

  List<ChatMessage> get _currentMessages {
    return switch (state) {
      ChatLoaded(:final messages) => List<ChatMessage>.from(messages),
      ChatError(:final messages) => List<ChatMessage>.from(messages),
      _ => <ChatMessage>[],
    };
  }

  String _formatError(Object error) {
    final message = error.toString();
    return message.startsWith('Exception: ') ? message.substring(11) : message;
  }
}

@riverpod
ChatRepository chatRepository(Ref ref) => getIt<ChatRepository>();
