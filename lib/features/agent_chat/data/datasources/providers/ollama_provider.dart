import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';
import 'llm_provider.dart';

const _systemPrompt =
    'You are FocusFlow, a productivity assistant. You help users manage '
    'tasks, schedule time blocks, and optimize their focus sessions. You can '
    'create, update, query tasks, manage the calendar, and control the '
    'Pomodoro timer. Be concise and action-oriented.';

/// Ollama local provider using streaming JSON lines (not SSE).
class OllamaProvider implements LlmProvider {
  OllamaProvider({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
  })  : _dio = dio,
        _secureStorage = secureStorage;

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  @override
  LlmProviderConfig get config => llmProviderConfigs[LlmProviderType.ollama]!;

  String get _baseUrl => config.baseUrl ?? 'http://localhost:11434';

  /// Convert Claude-format tool definitions to Ollama tool format.
  List<Map<String, dynamic>> _convertTools(
    List<Map<String, dynamic>> claudeTools,
  ) {
    return claudeTools.map((tool) {
      return <String, dynamic>{
        'type': 'function',
        'function': {
          'name': tool['name'],
          'description': tool['description'],
          'parameters': tool['input_schema'],
        },
      };
    }).toList();
  }

  /// Convert domain [ChatMessage] list into Ollama chat messages format.
  List<Map<String, dynamic>> _buildMessages(List<ChatMessage> history) {
    final messages = <Map<String, dynamic>>[
      {'role': 'system', 'content': _systemPrompt},
    ];

    for (final m in history) {
      if (m.role == ChatRole.system) continue;

      if (m.functionResult != null) {
        messages.add({
          'role': 'tool',
          'content': m.functionResult,
        });
      } else if (m.functionCall != null) {
        messages.add({
          'role': 'assistant',
          'content': '',
          'tool_calls': [
            {
              'function': {
                'name': m.functionCall!.name,
                'arguments': m.functionCall!.arguments,
              },
            },
          ],
        });
      } else {
        messages.add({
          'role': m.role == ChatRole.user ? 'user' : 'assistant',
          'content': m.content,
        });
      }
    }

    return messages;
  }

  @override
  Stream<String> sendMessage(
    List<ChatMessage> history,
    List<Map<String, dynamic>> tools,
    String model,
    int maxTokens,
  ) async* {
    final url = '$_baseUrl/api/chat';

    final body = <String, dynamic>{
      'model': model,
      'messages': _buildMessages(history),
      'stream': true,
      'options': {
        'num_predict': maxTokens,
      },
      if (tools.isNotEmpty) 'tools': _convertTools(tools),
    };

    late final Response<ResponseBody> response;
    try {
      response = await _dio.post<ResponseBody>(
        url,
        data: jsonEncode(body),
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
          responseType: ResponseType.stream,
          validateStatus: (_) => true,
        ),
      );
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Connection failed: ${e.type.name}');
    }

    if (response.statusCode != null && response.statusCode! >= 400) {
      final errorBytes = <int>[];
      await for (final chunk in response.data!.stream) {
        errorBytes.addAll(chunk);
      }
      final errorBody = utf8.decode(errorBytes);
      throw Exception('${response.statusCode}: $errorBody');
    }

    yield* _parseJsonStream(response.data!.stream);
  }

  /// Parse Ollama streaming JSON lines.
  ///
  /// Each line is a complete JSON object with a `message` field containing
  /// `content` for text and optionally `tool_calls` for function calls.
  Stream<String> _parseJsonStream(Stream<List<int>> stream) async* {
    final buffer = StringBuffer();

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
        if (line.isEmpty) continue;

        try {
          final event = jsonDecode(line) as Map<String, dynamic>;
          final done = event['done'] as bool? ?? false;

          final message = event['message'] as Map<String, dynamic>?;
          if (message == null) {
            if (done) return;
            continue;
          }

          // Text content.
          final content = message['content'] as String?;
          if (content != null && content.isNotEmpty) {
            yield content;
          }

          // Tool calls.
          final toolCalls = message['tool_calls'] as List<dynamic>?;
          if (toolCalls != null) {
            for (final tc in toolCalls) {
              final tcMap = tc as Map<String, dynamic>;
              final function = tcMap['function'] as Map<String, dynamic>?;
              if (function == null) continue;

              final name = function['name'] as String? ?? '';
              final arguments = function['arguments'] as Map<String, dynamic>? ??
                  <String, dynamic>{};

              final toolJson = jsonEncode({
                'id': 'ollama_${DateTime.now().millisecondsSinceEpoch}',
                'name': name,
                'input': arguments,
              });
              yield '__TOOL_USE__$toolJson';
            }
          }

          if (done) return;
        } on FormatException {
          continue;
        }
      }
    }
  }
}
