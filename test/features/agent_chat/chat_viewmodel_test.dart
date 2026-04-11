import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';
import 'package:focusflow/features/agent_chat/domain/repositories/chat_repository.dart';
import 'package:focusflow/features/agent_chat/presentation/states/chat_state.dart';
import 'package:focusflow/features/agent_chat/presentation/viewmodels/chat_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockChatRepository extends Mock implements ChatRepository {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

final _now = DateTime(2026, 4, 11, 10, 0);

ChatMessage _userMsg({
  String id = 'u1',
  String content = 'Hello',
}) =>
    ChatMessage(
      id: id,
      role: ChatRole.user,
      content: content,
      createdAt: _now,
    );

ChatMessage _assistantMsg({
  String id = 'a1',
  String content = 'Hi there!',
  bool isStreaming = false,
}) =>
    ChatMessage(
      id: id,
      role: ChatRole.assistant,
      content: content,
      isStreaming: isStreaming,
      createdAt: _now,
    );

void main() {
  late MockChatRepository mockRepo;
  late ProviderContainer container;

  setUp(() {
    mockRepo = MockChatRepository();
  });

  tearDown(() {
    container.dispose();
  });

  ProviderContainer createContainer() {
    container = ProviderContainer(
      overrides: [
        chatRepositoryProvider.overrideWith((_) => mockRepo),
      ],
    );
    container.listen(chatViewmodelProvider, (_, __) {});
    return container;
  }

  // -----------------------------------------------------------------------
  // Tests
  // -----------------------------------------------------------------------

  group('ChatViewmodel', () {
    group('initial state', () {
      test('starts with ChatInitial', () {
        final c = createContainer();
        c.read(chatViewmodelProvider.notifier);

        final state = c.read(chatViewmodelProvider);
        expect(state, isA<ChatInitial>());
      });
    });

    group('send message', () {
      test('adds user message and gets assistant response', () async {
        final streamController = StreamController<ChatMessage>();

        when(() => mockRepo.sendMessage('Hello'))
            .thenAnswer((_) => streamController.stream);

        final c = createContainer();
        final notifier = c.read(chatViewmodelProvider.notifier);

        // Start sending.
        final future = notifier.sendMessage('Hello');

        // Emit an assistant message.
        streamController.add(_assistantMsg(content: 'Hi there!'));
        await Future<void>.delayed(Duration.zero);

        final state = c.read(chatViewmodelProvider);
        expect(state, isA<ChatLoaded>());
        final loaded = state as ChatLoaded;
        expect(loaded.messages.length, 1);
        expect(loaded.messages.first.content, 'Hi there!');

        // Close stream to complete.
        await streamController.close();
        await future;

        final finalState = c.read(chatViewmodelProvider) as ChatLoaded;
        expect(finalState.isTyping, isFalse);
      });

      test('ignores empty and whitespace-only messages', () async {
        final c = createContainer();
        final notifier = c.read(chatViewmodelProvider.notifier);

        await notifier.sendMessage('');
        await notifier.sendMessage('   ');

        final state = c.read(chatViewmodelProvider);
        expect(state, isA<ChatInitial>());
        verifyNever(() => mockRepo.sendMessage(any()));
      });

      test('sets isTyping while stream is active', () async {
        final streamController = StreamController<ChatMessage>();

        when(() => mockRepo.sendMessage('Hello'))
            .thenAnswer((_) => streamController.stream);

        final c = createContainer();
        final notifier = c.read(chatViewmodelProvider.notifier);

        final future = notifier.sendMessage('Hello');

        // Before any stream events, state should show isTyping from sendMessage.
        await Future<void>.delayed(Duration.zero);
        final typingState = c.read(chatViewmodelProvider) as ChatLoaded;
        expect(typingState.isTyping, isTrue);

        await streamController.close();
        await future;

        final finalState = c.read(chatViewmodelProvider) as ChatLoaded;
        expect(finalState.isTyping, isFalse);
      });
    });

    group('streaming updates', () {
      test('updates message in real-time by replacing same id', () async {
        final streamController = StreamController<ChatMessage>();

        when(() => mockRepo.sendMessage('Hello'))
            .thenAnswer((_) => streamController.stream);

        final c = createContainer();
        final notifier = c.read(chatViewmodelProvider.notifier);

        final future = notifier.sendMessage('Hello');

        // First streaming chunk.
        streamController
            .add(_assistantMsg(id: 'a1', content: 'Hi', isStreaming: true));
        await Future<void>.delayed(Duration.zero);

        var state = c.read(chatViewmodelProvider) as ChatLoaded;
        expect(state.messages.length, 1);
        expect(state.messages.first.content, 'Hi');
        expect(state.isTyping, isTrue);

        // Second streaming chunk (same id, more content).
        streamController.add(
          _assistantMsg(id: 'a1', content: 'Hi there!', isStreaming: true),
        );
        await Future<void>.delayed(Duration.zero);

        state = c.read(chatViewmodelProvider) as ChatLoaded;
        expect(state.messages.length, 1); // Still one message, updated.
        expect(state.messages.first.content, 'Hi there!');

        // Final chunk (done streaming).
        streamController
            .add(_assistantMsg(id: 'a1', content: 'Hi there! How can I help?'));
        await Future<void>.delayed(Duration.zero);

        state = c.read(chatViewmodelProvider) as ChatLoaded;
        expect(state.messages.length, 1);
        expect(state.messages.first.content, 'Hi there! How can I help?');
        expect(state.messages.first.isStreaming, isFalse);

        await streamController.close();
        await future;
      });

      test('appends new message when id differs', () async {
        final streamController = StreamController<ChatMessage>();

        when(() => mockRepo.sendMessage('Hello'))
            .thenAnswer((_) => streamController.stream);

        final c = createContainer();
        final notifier = c.read(chatViewmodelProvider.notifier);

        final future = notifier.sendMessage('Hello');

        streamController.add(_assistantMsg(id: 'a1', content: 'First'));
        await Future<void>.delayed(Duration.zero);

        streamController.add(_assistantMsg(id: 'a2', content: 'Second'));
        await Future<void>.delayed(Duration.zero);

        final state = c.read(chatViewmodelProvider) as ChatLoaded;
        expect(state.messages.length, 2);

        await streamController.close();
        await future;
      });
    });

    group('error state with messages preserved', () {
      test('stream error emits ChatError preserving existing messages',
          () async {
        final streamController = StreamController<ChatMessage>();

        when(() => mockRepo.sendMessage('Hello'))
            .thenAnswer((_) => streamController.stream);

        final c = createContainer();
        final notifier = c.read(chatViewmodelProvider.notifier);

        final future = notifier.sendMessage('Hello');

        // Emit a message first.
        streamController.add(_assistantMsg(id: 'a1', content: 'Partial'));
        await Future<void>.delayed(Duration.zero);

        // Then emit an error.
        streamController.addError(Exception('network error'));
        await Future<void>.delayed(Duration.zero);

        final state = c.read(chatViewmodelProvider);
        expect(state, isA<ChatError>());

        final errorState = state as ChatError;
        expect(errorState.message, contains('network error'));
        expect(errorState.messages.length, 1);
        expect(errorState.messages.first.content, 'Partial');

        await streamController.close();
        await future;
      });
    });

    group('clear history', () {
      test('resets state to initial and clears repository', () async {
        final streamController = StreamController<ChatMessage>();

        when(() => mockRepo.sendMessage('Hello'))
            .thenAnswer((_) => streamController.stream);
        when(() => mockRepo.clearHistory())
            .thenAnswer((_) async => const Right(null));

        final c = createContainer();
        final notifier = c.read(chatViewmodelProvider.notifier);

        // Send a message first so we have some state.
        final future = notifier.sendMessage('Hello');
        streamController.add(_assistantMsg());
        await streamController.close();
        await future;

        expect(c.read(chatViewmodelProvider), isA<ChatLoaded>());

        await notifier.clearHistory();

        final state = c.read(chatViewmodelProvider);
        expect(state, isA<ChatInitial>());
        verify(() => mockRepo.clearHistory()).called(1);
      });
    });

    group('retry', () {
      test('resends the last user message', () async {
        // First send - emit a user message echo then error (no close, so
        // onDone does not overwrite the error state).
        final firstController = StreamController<ChatMessage>();
        when(() => mockRepo.sendMessage('Hello'))
            .thenAnswer((_) => firstController.stream);

        final c = createContainer();
        final notifier = c.read(chatViewmodelProvider.notifier);

        // sendMessage sets up the stream listener and returns.
        unawaited(notifier.sendMessage('Hello'));
        await Future<void>.delayed(Duration.zero);

        firstController.add(_userMsg(id: 'u1', content: 'Hello'));
        await Future<void>.delayed(Duration.zero);

        firstController.addError(Exception('timeout'));
        await Future<void>.delayed(Duration.zero);

        // Verify error state with the user message preserved.
        expect(c.read(chatViewmodelProvider), isA<ChatError>());

        // Setup the retry call - sendMessage('Hello') will be called again
        // by retry(), which internally cancels the old subscription first.
        final retryController = StreamController<ChatMessage>();
        when(() => mockRepo.sendMessage('Hello'))
            .thenAnswer((_) => retryController.stream);

        unawaited(notifier.retry());
        await Future<void>.delayed(Duration.zero);

        retryController
            .add(_assistantMsg(id: 'a1', content: 'Retried response'));
        await Future<void>.delayed(Duration.zero);
        await retryController.close();
        await Future<void>.delayed(Duration.zero);

        final state = c.read(chatViewmodelProvider) as ChatLoaded;
        expect(state.messages.any((m) => m.content == 'Retried response'),
            isTrue);

        verify(() => mockRepo.sendMessage('Hello')).called(2);
      });

      test('does nothing when no messages exist', () async {
        final c = createContainer();
        final notifier = c.read(chatViewmodelProvider.notifier);

        await notifier.retry();

        final state = c.read(chatViewmodelProvider);
        expect(state, isA<ChatInitial>());
        verifyNever(() => mockRepo.sendMessage(any()));
      });
    });
  });
}
