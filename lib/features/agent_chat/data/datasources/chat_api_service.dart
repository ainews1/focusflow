import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/agent_chat/data/datasources/providers/llm_provider.dart';
import 'package:focusflow/features/agent_chat/data/datasources/providers/llm_provider_factory.dart';

/// Routes requests to the selected LLM provider.
///
/// Provider and model choice live in [SharedPreferences] (one model per
/// provider); API keys live in secure storage.
class ChatApiService {
  ChatApiService({
    Dio? dio,
    FlutterSecureStorage? secureStorage,
    SharedPreferences? prefs,
  })  : _dio = dio ?? Dio(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        _prefs = prefs;

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;
  final SharedPreferences? _prefs;

  static const _providerKey = 'llm_provider';

  String _modelKey(LlmProviderType type) => 'llm_model_${type.name}';

  LlmProviderType get selectedProviderType {
    final stored = _prefs?.getString(_providerKey);
    return availableProviders.firstWhere(
      (t) => t.name == stored,
      orElse: () => LlmProviderType.anthropic,
    );
  }

  // The old single `llm_model` key is ignored on purpose: the IDs it could
  // hold are retired.
  String get selectedModel =>
      _prefs?.getString(_modelKey(selectedProviderType)) ??
      currentProviderConfig.defaultModel;

  LlmProviderConfig get currentProviderConfig =>
      llmProviderConfigs[selectedProviderType]!;

  Future<void> setProvider(LlmProviderType type) async {
    await _prefs?.setString(_providerKey, type.name);
  }

  Future<void> setModel(String model) async {
    await _prefs?.setString(_modelKey(selectedProviderType), model);
  }

  /// Stores [key], or deletes the stored one when [key] is empty.
  Future<void> saveApiKey(LlmProviderType type, String key) async {
    final storageKey = llmProviderConfigs[type]!.apiKeyStorageKey;
    if (key.isEmpty) {
      await _secureStorage.delete(key: storageKey);
    } else {
      await _secureStorage.write(key: storageKey, value: key);
    }
  }

  Future<String?> getApiKey(LlmProviderType type) =>
      _secureStorage.read(key: llmProviderConfigs[type]!.apiKeyStorageKey);

  Future<bool> hasApiKey([LlmProviderType? type]) async {
    final providerType = type ?? selectedProviderType;
    if (!llmProviderConfigs[providerType]!.requiresApiKey) return true;
    final key = await getApiKey(providerType);
    return key != null && key.isNotEmpty;
  }

  Future<LlmProvider> _provider(LlmProviderType type) async {
    final config = llmProviderConfigs[type]!;
    final key = await getApiKey(type) ?? '';
    if (config.requiresApiKey && key.isEmpty) {
      throw LlmException(
        currentL10n.errNoKey(config.displayName),
      );
    }
    return createLlmProvider(type, dio: _dio, apiKey: key);
  }

  /// Streams one model reply from the selected provider.
  Stream<LlmEvent> stream({
    required String system,
    required List<LlmTurn> history,
    List<LlmTool> tools = const [],
    int? maxTokens,
  }) async* {
    final type = selectedProviderType;
    final provider = await _provider(type);
    // Small local and free-tier models reject very large output limits.
    final limit = switch (type) {
      LlmProviderType.groq || LlmProviderType.ollama => 4096,
      _ => 16000,
    };
    yield* provider.stream(
      LlmRequest(
        model: selectedModel,
        system: system,
        history: history,
        tools: tools,
        maxTokens: maxTokens ?? limit,
      ),
    );
  }

  /// Live model list from the selected provider.
  Future<List<String>> listModels() async =>
      (await _provider(selectedProviderType)).listModels();
}
