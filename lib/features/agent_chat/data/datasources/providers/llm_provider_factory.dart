import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'llm_provider.dart';
import 'anthropic_provider.dart';
import 'openai_provider.dart';
import 'google_provider.dart';
import 'mistral_provider.dart';
import 'openrouter_provider.dart';
import 'groq_provider.dart';
import 'ollama_provider.dart';

/// Factory that creates the appropriate [LlmProvider] for a given type.
class LlmProviderFactory {
  LlmProviderFactory({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
  })  : _dio = dio,
        _secureStorage = secureStorage;

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  /// Create a provider instance for the given [type].
  LlmProvider create(LlmProviderType type) {
    return switch (type) {
      LlmProviderType.anthropic => AnthropicProvider(
          dio: _dio,
          secureStorage: _secureStorage,
        ),
      LlmProviderType.openai => OpenAiProvider(
          dio: _dio,
          secureStorage: _secureStorage,
        ),
      LlmProviderType.google => GoogleProvider(
          dio: _dio,
          secureStorage: _secureStorage,
        ),
      LlmProviderType.mistral => MistralProvider(
          dio: _dio,
          secureStorage: _secureStorage,
        ),
      LlmProviderType.openRouter => OpenRouterProvider(
          dio: _dio,
          secureStorage: _secureStorage,
        ),
      LlmProviderType.groq => GroqProvider(
          dio: _dio,
          secureStorage: _secureStorage,
        ),
      LlmProviderType.ollama => OllamaProvider(
          dio: _dio,
          secureStorage: _secureStorage,
        ),
    };
  }
}
