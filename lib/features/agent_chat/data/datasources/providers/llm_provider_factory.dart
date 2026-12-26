import 'package:dio/dio.dart';

import 'anthropic_provider.dart';
import 'chat_completions_provider.dart';
import 'google_provider.dart';
import 'llm_provider.dart';
import 'openai_provider.dart';

const ollamaBaseUrl = 'http://localhost:11434';

/// Creates the [LlmProvider] for [type] with the given [apiKey].
LlmProvider createLlmProvider(
  LlmProviderType type, {
  required Dio dio,
  required String apiKey,
}) {
  return switch (type) {
    LlmProviderType.anthropic => AnthropicProvider(dio: dio, apiKey: apiKey),
    LlmProviderType.openai => OpenAiProvider(dio: dio, apiKey: apiKey),
    LlmProviderType.google => GoogleProvider(dio: dio, apiKey: apiKey),
    LlmProviderType.mistral => ChatCompletionsProvider(
        dio: dio,
        apiKey: apiKey,
        baseUrl: 'https://api.mistral.ai/v1',
        shortToolIds: true,
      ),
    LlmProviderType.openRouter => ChatCompletionsProvider(
        dio: dio,
        apiKey: apiKey,
        baseUrl: 'https://openrouter.ai/api/v1',
        extraHeaders: const {'X-Title': 'FocusFlow'},
      ),
    LlmProviderType.groq => ChatCompletionsProvider(
        dio: dio,
        apiKey: apiKey,
        baseUrl: 'https://api.groq.com/openai/v1',
      ),
    LlmProviderType.ollama => ChatCompletionsProvider(
        dio: dio,
        baseUrl: '$ollamaBaseUrl/v1',
      ),
  };
}
