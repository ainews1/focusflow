import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';
import 'llm_provider.dart';

/// System prompt shared across all providers.
const anthropicSystemPrompt =
    'You are FocusFlow, a productivity assistant. You help users manage '
    'tasks, schedule time blocks, and optimize their focus sessions. You can '
    'create, update, query tasks, manage the calendar, and control the '
    'Pomodoro timer. Be concise and action-oriented.';

/// Anthropic / Claude provider using the Messages API with SSE streaming.
class AnthropicProvider implements LlmProvider {
  AnthropicProvider({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
  })  : _dio = dio,
        _secureStorage = secureStorage;

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  static const _apiUrl = 'https://api.anthropic.com/v1/messages';
  static const _apiVersion = '2023-06-01';

  @override
  LlmProviderConfig get config => llmProviderConfigs[LlmProviderType.anthropic]!;

  Future<String> _getApiKey() async {
    final key = await _secureStorage.read(key: config.apiKeyStorageKey);
    if (key == null || key.isEmpty) {
      throw Exception(
        'Anthropic API key not found. Please add your key in Settings.',
      );
    }
    return key;
  }

  /// Convert domain [ChatMessage] list into Claude messages API format.
  List<Map<String, dynamic>> _buildMessages(List<ChatMessage> history) {
    return history.where((m) => m.role != ChatRole.system).map((m) {
      if (m.functionResult != null) {
        return <String, dynamic>{
          'role': 'user',
          'content': [
            {
              'type': 'tool_result',
              'tool_use_id': m.id,
              'content': m.functionResult,
            },
          ],
        };
      }

      if (m.functionCall != null) {
        return <String, dynamic>{
          'role': 'assistant',
          'content': [
            {
              'type': 'tool_use',
              'id': m.id,
              'name': m.functionCall!.name,
              'input': m.functionCall!.arguments,
            },
          ],
        };
      }

      return <String, dynamic>{
        'role': m.role == ChatRole.user ? 'user' : 'assistant',
        'content': m.content,
      };
    }).toList();
  }

  @override
  Stream<String> sendMessage(
    List<ChatMessage> history,
    List<Map<String, dynamic>> tools,
    String model,
    int maxTokens,
  ) async* {
    final apiKey = await _getApiKey();

    final body = <String, dynamic>{
      'model': model,
      'max_tokens': maxTokens,
      'system': anthropicSystemPrompt,
      'messages': _buildMessages(history),
      'stream': true,
      if (tools.isNotEmpty) 'tools': tools,
    };

    late final Response<ResponseBody> response;
    try {
      response = await _dio.post<ResponseBody>(
        _apiUrl,
        data: jsonEncode(body),
        options: Options(
          headers: {
            'x-api-key': apiKey,
            'anthropic-version': _apiVersion,
            'content-type': 'application/json',
            'accept': 'text/event-stream',
          },
          responseType: ResponseType.stream,
          // Accept all status codes so we can read error bodies.
          validateStatus: (_) => true,
        ),
      );
    } on DioException catch (e) {
      throw Exception(
        e.message ?? 'Connection failed: ${e.type.name}',
      );
    }

    // Read the body for non-2xx responses to surface the actual API error.
    if (response.statusCode != null && response.statusCode! >= 400) {
      final errorBytes = <int>[];
      await for (final chunk in response.data!.stream) {
        errorBytes.addAll(chunk);
      }
      final errorBody = utf8.decode(errorBytes);
      try {
        final errorJson = jsonDecode(errorBody) as Map<String, dynamic>;
        final errorObj = errorJson['error'] as Map<String, dynamic>?;
        final msg = errorObj?['message'] as String? ?? errorBody;
        throw Exception(
          '${response.statusCode}: $msg',
        );
      } catch (e) {
        if (e is Exception && e.toString().contains(':')) rethrow;
        throw Exception(
          '${response.statusCode}: $errorBody',
        );
      }
    }

    final stream = response.data!.stream;
    final buffer = StringBuffer();
    String? currentToolId;
    String? currentToolName;
    final toolInputBuffer = StringBuffer();
    var insideToolUse = false;

    await for (final chunk in stream) {
      buffer.write(utf8.decode(chunk));
      final raw = buffer.toString();
      final lines = raw.split('\n');

      // Keep the last potentially-incomplete line in the buffer.
      buffer
        ..clear()
        ..write(lines.last);

      for (var i = 0; i < lines.length - 1; i++) {
        final line = lines[i].trim();
        if (!line.startsWith('data: ')) continue;
        final data = line.substring(6);
        if (data == '[DONE]') return;

        try {
          final event = jsonDecode(data) as Map<String, dynamic>;
          final type = event['type'] as String?;

          if (type == 'content_block_start') {
            final block = event['content_block'] as Map<String, dynamic>?;
            if (block != null && block['type'] == 'tool_use') {
              insideToolUse = true;
              currentToolId = block['id'] as String?;
              currentToolName = block['name'] as String?;
              toolInputBuffer.clear();
            }
          } else if (type == 'content_block_delta') {
            final delta = event['delta'] as Map<String, dynamic>?;
            if (delta == null) continue;

            if (insideToolUse && delta['type'] == 'input_json_delta') {
              toolInputBuffer.write(delta['partial_json'] ?? '');
            } else if (delta['type'] == 'text_delta') {
              yield delta['text'] as String? ?? '';
            }
          } else if (type == 'content_block_stop' && insideToolUse) {
            insideToolUse = false;
            final toolJson = jsonEncode({
              'id': currentToolId,
              'name': currentToolName,
              'input': toolInputBuffer.toString().isEmpty
                  ? <String, dynamic>{}
                  : jsonDecode(toolInputBuffer.toString()),
            });
            yield '__TOOL_USE__$toolJson';
            currentToolId = null;
            currentToolName = null;
            toolInputBuffer.clear();
          } else if (type == 'message_stop') {
            return;
          }
        } on FormatException {
          // Ignore malformed JSON lines in the SSE stream.
          continue;
        }
      }
    }
  }
}
