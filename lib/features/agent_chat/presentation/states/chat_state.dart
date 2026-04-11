import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';

part 'chat_state.freezed.dart';

@freezed
sealed class ChatState with _$ChatState {
  const factory ChatState.initial() = ChatInitial;

  const factory ChatState.loaded({
    required List<ChatMessage> messages,
    @Default(false) bool isTyping,
  }) = ChatLoaded;

  const factory ChatState.error({
    required String message,
    @Default([]) List<ChatMessage> messages,
  }) = ChatError;
}
