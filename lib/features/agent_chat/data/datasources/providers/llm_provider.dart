import 'package:flutter/foundation.dart';

enum LlmProviderType {
  anthropic,
  openai,
  google,
  mistral,
  openRouter,
  groq,
  ollama,
}

class LlmProviderConfig {
  const LlmProviderConfig({
    required this.type,
    required this.displayName,
    required this.apiKeyStorageKey,
    required this.defaultModel,
    required this.availableModels,
    this.apiKeyUrl,
    this.requiresApiKey = true,
  });

  final LlmProviderType type;
  final String displayName;
  final String apiKeyStorageKey;
  final String? apiKeyUrl;
  final String defaultModel;

  /// Suggestions only. The settings page can also fetch the live list or take
  /// a typed model ID, so the app keeps working when providers ship new models.
  final List<String> availableModels;
  final bool requiresApiKey;
}

/// A tool the model may call. [schema] is a JSON Schema object.
class LlmTool {
  const LlmTool({
    required this.name,
    required this.description,
    required this.schema,
  });

  final String name;
  final String description;
  final Map<String, dynamic> schema;
}

class LlmToolCall {
  const LlmToolCall({
    required this.id,
    required this.name,
    required this.arguments,
  });

  final String id;
  final String name;
  final Map<String, dynamic> arguments;
}

class LlmToolResult {
  const LlmToolResult({
    required this.callId,
    required this.name,
    required this.content,
    this.isError = false,
  });

  final String callId;
  final String name;
  final String content;
  final bool isError;
}

/// Provider-neutral conversation history.
sealed class LlmTurn {
  const LlmTurn();
}

class UserTurn extends LlmTurn {
  const UserTurn(this.text);
  final String text;
}

class AssistantTurn extends LlmTurn {
  const AssistantTurn({this.text = '', this.toolCalls = const [], this.raw});

  final String text;
  final List<LlmToolCall> toolCalls;

  /// The provider's own representation of this turn (thinking blocks, thought
  /// signatures, reasoning items). Replayed verbatim inside a tool loop. Only
  /// set by the provider that produced it; rebuilt history leaves it null.
  final Object? raw;
}

class ToolResultsTurn extends LlmTurn {
  const ToolResultsTurn(this.results);
  final List<LlmToolResult> results;
}

class LlmRequest {
  const LlmRequest({
    required this.model,
    required this.system,
    required this.history,
    this.tools = const [],
    this.maxTokens = 16000,
  });

  final String model;
  final String system;
  final List<LlmTurn> history;
  final List<LlmTool> tools;
  final int maxTokens;
}

sealed class LlmEvent {
  const LlmEvent();
}

class LlmTextDelta extends LlmEvent {
  const LlmTextDelta(this.text);
  final String text;
}

/// Always the last event of a successful stream.
class LlmCompleted extends LlmEvent {
  const LlmCompleted(this.turn, {this.truncated = false});
  final AssistantTurn turn;
  final bool truncated;
}

class LlmException implements Exception {
  const LlmException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

abstract interface class LlmProvider {
  Stream<LlmEvent> stream(LlmRequest request);

  /// Model IDs the account can use, newest or alphabetical as the API returns.
  Future<List<String>> listModels();
}

/// Static registry of all provider configs.
/// Ollama runs on the same computer as the app, so phones cannot use it.
bool get offersOllama =>
    defaultTargetPlatform != TargetPlatform.android &&
    defaultTargetPlatform != TargetPlatform.iOS;

/// The providers that can work on this device.
List<LlmProviderType> get availableProviders => [
      for (final type in LlmProviderType.values)
        if (type != LlmProviderType.ollama || offersOllama) type,
    ];

const llmProviderConfigs = <LlmProviderType, LlmProviderConfig>{
  LlmProviderType.anthropic: LlmProviderConfig(
    type: LlmProviderType.anthropic,
    displayName: 'Anthropic',
    apiKeyStorageKey: 'claude_api_key',
    apiKeyUrl: 'https://console.anthropic.com/settings/keys',
    defaultModel: 'claude-sonnet-5-6',
    availableModels: [
      'claude-sonnet-5-6',
      'claude-opus-5-6',
      'claude-haiku-5-5',
      'claude-fable-5-2',
    ],
  ),
  LlmProviderType.openai: LlmProviderConfig(
    type: LlmProviderType.openai,
    displayName: 'OpenAI',
    apiKeyStorageKey: 'openai_api_key',
    apiKeyUrl: 'https://platform.openai.com/api-keys',
    defaultModel: 'gpt-6.2-sol',
    availableModels: [
      'gpt-6.2-sol',
      'gpt-6.3-astra',
      'gpt-6.1-terra',
      'gpt-6-luna',
    ],
  ),
  LlmProviderType.google: LlmProviderConfig(
    type: LlmProviderType.google,
    displayName: 'Google Gemini',
    apiKeyStorageKey: 'google_api_key',
    apiKeyUrl: 'https://aistudio.google.com/apikey',
    defaultModel: 'gemini-helium',
    availableModels: [
      'gemini-helium',
      'gemini-4-neon',
      'gemini-4-carbon',
      'gemini-3.5-flash-lite',
    ],
  ),
  LlmProviderType.mistral: LlmProviderConfig(
    type: LlmProviderType.mistral,
    displayName: 'Mistral',
    apiKeyStorageKey: 'mistral_api_key',
    apiKeyUrl: 'https://console.mistral.ai/api-keys',
    defaultModel: 'mistral-large-latest',
    availableModels: [
      'mistral-large-latest',
      'mistral-medium-latest',
      'mistral-small-latest',
    ],
  ),
  LlmProviderType.openRouter: LlmProviderConfig(
    type: LlmProviderType.openRouter,
    displayName: 'OpenRouter',
    apiKeyStorageKey: 'openrouter_api_key',
    apiKeyUrl: 'https://openrouter.ai/keys',
    defaultModel: 'anthropic/claude-sonnet-5.6',
    availableModels: [
      'anthropic/claude-sonnet-5.6',
      'openai/gpt-6.2-sol',
      'google/gemini-helium',
      'deepseek/deepseek-v4.1-flash',
    ],
  ),
  LlmProviderType.groq: LlmProviderConfig(
    type: LlmProviderType.groq,
    displayName: 'Groq',
    apiKeyStorageKey: 'groq_api_key',
    apiKeyUrl: 'https://console.groq.com/keys',
    defaultModel: 'openai/gpt-oss-120b',
    availableModels: ['openai/gpt-oss-120b', 'openai/gpt-oss-20b'],
  ),
  LlmProviderType.ollama: LlmProviderConfig(
    type: LlmProviderType.ollama,
    displayName: 'Ollama (Local)',
    apiKeyStorageKey: 'ollama_api_key',
    defaultModel: 'llama3.2',
    availableModels: ['llama3.2', 'qwen2.5', 'mistral'],
    requiresApiKey: false,
  ),
};
