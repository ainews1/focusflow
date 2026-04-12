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

/// OpenAI provider using the Chat Completions API with SSE streaming.
class OpenAiProvider implements LlmProvider {
  OpenAiProvider({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
  })  : _dio = dio,
        _secureStorage = secureStorage;

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  static const _apiUrl = 'https://api.openai.com/v1/chat/completions';

  @override
  LlmProviderConfig get config => llmProviderConfigs[LlmProviderType.openai]!;

  Future<String> _getApiKey() async {
    final key = await _secureStorage.read(key: config.apiKeyStorageKey);
    if (key == null || key.isEmpty) {
      throw Exception(
        'OpenAI API key not found. Please add your key in Settings.',
      );
    }
    return key;
  }

  /// Convert Claude-format tool definitions to OpenAI function-calling format.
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

  /// Convert domain [ChatMessage] list into OpenAI messages format.
  List<Map<String, dynamic>> _buildMessages(List<ChatMessage> history) {
    final messages = <Map<String, dynamic>>[
      {'role': 'system', 'content': _systemPrompt},
    ];

    for (final m in history) {
      if (m.role == ChatRole.system) continue;

      if (m.functionResult != null) {
        messages.add({
          'role': 'tool',
          'tool_call_id': m.id,
          'content': m.functionResult,
        });
      } else if (m.functionCall != null) {
        messages.add({
          'role': 'assistant',
          'content': null,
          'tool_calls': [
            {
              'id': m.id,
              'type': 'function',
              'function': {
                'name': m.functionCall!.name,
                'arguments': jsonEncode(m.functionCall!.arguments),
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
    final apiKey = await _getApiKey();

    final body = <String, dynamic>{
      'model': model,
      'max_tokens': maxTokens,
      'messages': _buildMessages(history),
      'stream': true,
      if (tools.isNotEmpty) 'tools': _convertTools(tools),
    };

    late final Response<ResponseBody> response;
    try {
      response = await _dio.post<ResponseBody>(
        _apiUrl,
        data: jsonEncode(body),
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
            'Accept': 'text/event-stream',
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
      try {
        final errorJson = jsonDecode(errorBody) as Map<String, dynamic>;
        final errorObj = errorJson['error'] as Map<String, dynamic>?;
        final msg = errorObj?['message'] as String? ?? errorBody;
        throw Exception('${response.statusCode}: $msg');
      } catch (e) {
        if (e is Exception && e.toString().contains(':')) rethrow;
        throw Exception('${response.statusCode}: $errorBody');
      }
    }

    yield* _parseOpenAiSseStream(response.data!.stream);
  }

  /// Parse the OpenAI SSE stream, yielding text deltas and tool-use markers.
  Stream<String> _parseOpenAiSseStream(Stream<List<int>> stream) async* {
    final buffer = StringBuffer();

    // Accumulators for streamed tool calls (keyed by tool call index).
    final toolCallIds = <int, String>{};
    final toolCallNames = <int, String>{};
    final toolCallArgs = <int, StringBuffer>{};

    await for (final chunk in stream) {
      buffer.write(utf8.decode(chunk));
      final raw = buffer.toString();
      final lines = raw.split('\n');

      buffer
        ..clear()
        ..write(lines.last);

      for (var i = 0; i < lines.length - 1; i++) {
        final line = lines[i].trim();
        if (!line.startsWith('data: ')) continue;
        final data = line.substring(6);
        if (data == '[DONE]') {
          // Flush any pending tool calls.
          yield* _flushToolCalls(toolCallIds, toolCallNames, toolCallArgs);
          return;
        }

        try {
          final event = jsonDecode(data) as Map<String, dynamic>;
          final choices = event['choices'] as List<dynamic>?;
          if (choices == null || choices.isEmpty) continue;

          final choice = choices[0] as Map<String, dynamic>;
          final delta = choice['delta'] as Map<String, dynamic>?;
          final finishReason = choice['finish_reason'] as String?;

          if (delta != null) {
            // Text content.
            final content = delta['content'] as String?;
            if (content != null) yield content;

            // Tool calls.
            final toolCalls = delta['tool_calls'] as List<dynamic>?;
            if (toolCalls != null) {
              for (final tc in toolCalls) {
                final tcMap = tc as Map<String, dynamic>;
                final index = tcMap['index'] as int? ?? 0;
                final id = tcMap['id'] as String?;
                final function = tcMap['function'] as Map<String, dynamic>?;

                if (id != null) toolCallIds[index] = id;
                if (function != null) {
                  final name = function['name'] as String?;
                  if (name != null) toolCallNames[index] = name;
                  final args = function['arguments'] as String?;
                  if (args != null) {
                    toolCallArgs.putIfAbsent(index, () => StringBuffer());
                    toolCallArgs[index]!.write(args);
                  }
                }
              }
            }
          }

          if (finishReason == 'tool_calls' || finishReason == 'stop') {
            yield* _flushToolCalls(toolCallIds, toolCallNames, toolCallArgs);
          }
        } on FormatException {
          continue;
        }
      }
    }

    // Flush remaining tool calls on stream end.
    yield* _flushToolCalls(toolCallIds, toolCallNames, toolCallArgs);
  }

  /// Emit accumulated tool calls as `__TOOL_USE__` prefixed JSON strings.
  Stream<String> _flushToolCalls(
    Map<int, String> ids,
    Map<int, String> names,
    Map<int, StringBuffer> args,
  ) async* {
    if (ids.isEmpty) return;

    for (final index in ids.keys.toList()..sort()) {
      final id = ids[index]!;
      final name = names[index] ?? '';
      final rawArgs = args[index]?.toString() ?? '{}';

      dynamic parsedInput;
      try {
        parsedInput = jsonDecode(rawArgs);
      } on FormatException {
        parsedInput = <String, dynamic>{};
      }

      final toolJson = jsonEncode({
        'id': id,
        'name': name,
        'input': parsedInput,
      });
      yield '__TOOL_USE__$toolJson';
    }

    ids.clear();
    names.clear();
    args.clear();
  }
}
