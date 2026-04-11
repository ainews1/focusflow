import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';

enum LlmProviderType { anthropic, openai, google, mistral, openRouter, ollama }

class LlmProviderConfig {
  const LlmProviderConfig({
    required this.type,
    required this.displayName,
    required this.apiKeyStorageKey,
    this.baseUrl,
    required this.defaultModel,
    required this.availableModels,
    this.requiresApiKey = true,
  });

  final LlmProviderType type;
  final String displayName;
  final String apiKeyStorageKey;
  final String? baseUrl;
  final String defaultModel;
  final List<String> availableModels;
  final bool requiresApiKey;
}

abstract class LlmProvider {
  LlmProviderConfig get config;

  Stream<String> sendMessage(
    List<ChatMessage> history,
    List<Map<String, dynamic>> tools,
    String model,
    int maxTokens,
  );
}

/// Static registry of all provider configs.
const llmProviderConfigs = <LlmProviderType, LlmProviderConfig>{
  LlmProviderType.anthropic: LlmProviderConfig(
    type: LlmProviderType.anthropic,
    displayName: 'Anthropic',
    apiKeyStorageKey: 'claude_api_key',
    defaultModel: 'claude-sonnet-4-20250514',
    availableModels: [
      'claude-opus-4-20250514',
      'claude-sonnet-4-20250514',
      'claude-haiku-4-5-20251001',
    ],
  ),
  LlmProviderType.openai: LlmProviderConfig(
    type: LlmProviderType.openai,
    displayName: 'OpenAI',
    apiKeyStorageKey: 'openai_api_key',
    defaultModel: 'gpt-4o',
    availableModels: [
      'gpt-4o',
      'gpt-4o-mini',
      'gpt-4.1',
      'gpt-4.1-mini',
      'gpt-4.1-nano',
      'o4-mini',
      'o3',
      'o3-mini',
    ],
  ),
  LlmProviderType.google: LlmProviderConfig(
    type: LlmProviderType.google,
    displayName: 'Google Gemini',
    apiKeyStorageKey: 'google_api_key',
    defaultModel: 'gemini-2.5-flash',
    availableModels: [
      'gemini-2.5-pro',
      'gemini-2.5-flash',
      'gemini-2.0-flash',
    ],
  ),
  LlmProviderType.mistral: LlmProviderConfig(
    type: LlmProviderType.mistral,
    displayName: 'Mistral',
    apiKeyStorageKey: 'mistral_api_key',
    defaultModel: 'mistral-large-latest',
    availableModels: [
      'mistral-large-latest',
      'mistral-medium-latest',
      'mistral-small-latest',
      'codestral-latest',
    ],
  ),
  LlmProviderType.openRouter: LlmProviderConfig(
    type: LlmProviderType.openRouter,
    displayName: 'OpenRouter',
    apiKeyStorageKey: 'openrouter_api_key',
    defaultModel: 'anthropic/claude-sonnet-4',
    availableModels: [
      'anthropic/claude-sonnet-4',
      'openai/gpt-4o',
      'google/gemini-2.5-pro',
      'meta-llama/llama-4-maverick',
      'deepseek/deepseek-r1',
    ],
  ),
  LlmProviderType.ollama: LlmProviderConfig(
    type: LlmProviderType.ollama,
    displayName: 'Ollama (Local)',
    apiKeyStorageKey: 'ollama_api_key',
    baseUrl: 'http://localhost:11434',
    defaultModel: 'llama3.2',
    availableModels: [
      'llama3.2',
      'llama3.1',
      'mistral',
      'codellama',
      'qwen2.5',
    ],
    requiresApiKey: false,
  ),
};
