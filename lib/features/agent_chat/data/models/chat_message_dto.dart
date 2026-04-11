import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';

import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';

part 'chat_message_dto.g.dart';

// ---------------------------------------------------------------------------
// AgentFunctionCallDto
// ---------------------------------------------------------------------------

@JsonSerializable()
class AgentFunctionCallDto {
  final String name;
  final Map<String, dynamic> arguments;

  const AgentFunctionCallDto({
    required this.name,
    required this.arguments,
  });

  factory AgentFunctionCallDto.fromJson(Map<String, dynamic> json) =>
      _$AgentFunctionCallDtoFromJson(json);
  Map<String, dynamic> toJson() => _$AgentFunctionCallDtoToJson(this);

  AgentFunctionCall toEntity() => AgentFunctionCall(
        name: name,
        arguments: arguments,
      );

  static AgentFunctionCallDto fromEntity(AgentFunctionCall entity) =>
      AgentFunctionCallDto(
        name: entity.name,
        arguments: entity.arguments,
      );

  /// Encode to a JSON string for Drift text column storage.
  String toJsonString() => jsonEncode(toJson());

  /// Decode from a JSON string stored in a Drift text column.
  static AgentFunctionCallDto fromJsonString(String source) =>
      AgentFunctionCallDto.fromJson(
        jsonDecode(source) as Map<String, dynamic>,
      );
}

// ---------------------------------------------------------------------------
// ChatMessageDto
// ---------------------------------------------------------------------------

@JsonSerializable()
class ChatMessageDto {
  final String id;

  /// Stored as string: 'user', 'assistant', 'system'.
  final String role;

  final String content;

  /// Serialised as JSON string for Drift storage; structured map for API JSON.
  final String? functionCall;
  final String? functionResult;
  final bool isStreaming;

  /// ISO 8601 string.
  final String createdAt;

  const ChatMessageDto({
    required this.id,
    required this.role,
    required this.content,
    this.functionCall,
    this.functionResult,
    this.isStreaming = false,
    required this.createdAt,
  });

  factory ChatMessageDto.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageDtoFromJson(json);
  Map<String, dynamic> toJson() => _$ChatMessageDtoToJson(this);

  // ---- Mappers -------------------------------------------------------------

  ChatMessage toEntity() => ChatMessage(
        id: id,
        role: ChatRole.values.firstWhere((r) => r.name == role),
        content: content,
        functionCall: functionCall != null
            ? AgentFunctionCallDto.fromJsonString(functionCall!).toEntity()
            : null,
        functionResult: functionResult,
        isStreaming: isStreaming,
        createdAt: DateTime.parse(createdAt),
      );

  static ChatMessageDto fromEntity(ChatMessage entity) => ChatMessageDto(
        id: entity.id,
        role: entity.role.name,
        content: entity.content,
        functionCall: entity.functionCall != null
            ? AgentFunctionCallDto.fromEntity(entity.functionCall!)
                .toJsonString()
            : null,
        functionResult: entity.functionResult,
        isStreaming: entity.isStreaming,
        createdAt: entity.createdAt.toIso8601String(),
      );
}
