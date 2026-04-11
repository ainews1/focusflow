import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';
import 'package:focusflow/features/agent_chat/data/datasources/providers/llm_provider.dart';
import 'package:focusflow/features/agent_chat/data/datasources/providers/llm_provider_factory.dart';

/// Service that routes chat messages to the selected LLM provider.
///
/// Provider selection and model choice are persisted in [SharedPreferences].
class ChatApiService {
  ChatApiService({
    Dio? dio,
    FlutterSecureStorage? secureStorage,
    SharedPreferences? prefs,
    this.maxTokens = 1024,
  })  : _dio = dio ?? Dio(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        _prefs = prefs;

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;
  final SharedPreferences? _prefs;
  final int maxTokens;

  static const _providerKey = 'llm_provider';
  static const _modelKey = 'llm_model';

  late final _factory = LlmProviderFactory(
    dio: _dio,
    secureStorage: _secureStorage,
  );

  /// Get the currently selected provider type.
  LlmProviderType get selectedProviderType {
    final stored = _prefs?.getString(_providerKey);
    if (stored != null) {
      return LlmProviderType.values.firstWhere(
        (t) => t.name == stored,
        orElse: () => LlmProviderType.anthropic,
      );
    }
    return LlmProviderType.anthropic;
  }

  /// Get the currently selected model for the active provider.
  String get selectedModel {
    final stored = _prefs?.getString(_modelKey);
    if (stored != null) return stored;
    return llmProviderConfigs[selectedProviderType]!.defaultModel;
  }

  /// Get the config for the currently selected provider.
  LlmProviderConfig get currentProviderConfig =>
      llmProviderConfigs[selectedProviderType]!;

  /// Persist the selected provider.
  Future<void> setProvider(LlmProviderType type) async {
    await _prefs?.setString(_providerKey, type.name);
    // Reset model to default when switching providers.
    final defaultModel = llmProviderConfigs[type]!.defaultModel;
    await _prefs?.setString(_modelKey, defaultModel);
  }

  /// Persist the selected model.
  Future<void> setModel(String model) async {
    await _prefs?.setString(_modelKey, model);
  }

  /// Save an API key for a specific provider.
  Future<void> saveApiKey(LlmProviderType type, String key) async {
    final storageKey = llmProviderConfigs[type]!.apiKeyStorageKey;
    await _secureStorage.write(key: storageKey, value: key);
  }

  /// Read the API key for a specific provider.
  Future<String?> getApiKey(LlmProviderType type) async {
    final storageKey = llmProviderConfigs[type]!.apiKeyStorageKey;
    return _secureStorage.read(key: storageKey);
  }

  /// Check if the current provider has an API key configured.
  Future<bool> hasApiKey([LlmProviderType? type]) async {
    final providerType = type ?? selectedProviderType;
    final config = llmProviderConfigs[providerType]!;
    if (!config.requiresApiKey) return true;
    final key = await _secureStorage.read(key: config.apiKeyStorageKey);
    return key != null && key.isNotEmpty;
  }

  /// Send a message via the currently selected provider.
  Stream<String> sendMessage(
    List<ChatMessage> history,
    List<Map<String, dynamic>> tools,
  ) {
    final provider = _factory.create(selectedProviderType);
    return provider.sendMessage(history, tools, selectedModel, maxTokens);
  }
}
