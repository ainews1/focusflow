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

/// Google Gemini provider using the `streamGenerateContent` API with SSE.
class GoogleProvider implements LlmProvider {
  GoogleProvider({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
  })  : _dio = dio,
        _secureStorage = secureStorage;

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  @override
  LlmProviderConfig get config => llmProviderConfigs[LlmProviderType.google]!;

  Future<String> _getApiKey() async {
    final key = await _secureStorage.read(key: config.apiKeyStorageKey);
    if (key == null || key.isEmpty) {
      throw Exception(
        'Google API key not found. Please add your key in Settings.',
      );
    }
    return key;
  }

  /// Convert Claude-format tool definitions to Gemini `functionDeclarations`.
  List<Map<String, dynamic>> _convertTools(
    List<Map<String, dynamic>> claudeTools,
  ) {
    if (claudeTools.isEmpty) return [];

    final declarations = claudeTools.map((tool) {
      return <String, dynamic>{
        'name': tool['name'],
        'description': tool['description'],
        'parameters': tool['input_schema'],
      };
    }).toList();

    return [
      {
        'functionDeclarations': declarations,
      },
    ];
  }

  /// Convert domain [ChatMessage] list into Gemini content format.
  ///
  /// Gemini uses "user" and "model" roles (not "assistant").
  List<Map<String, dynamic>> _buildContents(List<ChatMessage> history) {
    final contents = <Map<String, dynamic>>[];

    for (final m in history) {
      if (m.role == ChatRole.system) continue;

      if (m.functionResult != null) {
        contents.add({
          'role': 'user',
          'parts': [
            {
              'functionResponse': {
                'name': m.functionCall?.name ?? m.id,
                'response': {
                  'result': m.functionResult,
                },
              },
            },
          ],
        });
      } else if (m.functionCall != null) {
        contents.add({
          'role': 'model',
          'parts': [
            {
              'functionCall': {
                'name': m.functionCall!.name,
                'args': m.functionCall!.arguments,
              },
            },
          ],
        });
      } else {
        contents.add({
          'role': m.role == ChatRole.user ? 'user' : 'model',
          'parts': [
            {'text': m.content},
          ],
        });
      }
    }

    return contents;
  }

  @override
  Stream<String> sendMessage(
    List<ChatMessage> history,
    List<Map<String, dynamic>> tools,
    String model,
    int maxTokens,
  ) async* {
    final apiKey = await _getApiKey();
    final url =
        '$_baseUrl/$model:streamGenerateContent?alt=sse&key=$apiKey';

    final body = <String, dynamic>{
      'contents': _buildContents(history),
      'systemInstruction': {
        'parts': [
          {'text': _systemPrompt},
        ],
      },
      'generationConfig': {
        'maxOutputTokens': maxTokens,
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

    yield* _parseSseStream(response.data!.stream);
  }

  /// Parse Gemini SSE stream, yielding text deltas and tool-use markers.
  Stream<String> _parseSseStream(Stream<List<int>> stream) async* {
    final buffer = StringBuffer();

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
        if (data == '[DONE]') return;

        try {
          final event = jsonDecode(data) as Map<String, dynamic>;
          final candidates = event['candidates'] as List<dynamic>?;
          if (candidates == null || candidates.isEmpty) continue;

          final candidate = candidates[0] as Map<String, dynamic>;
          final content = candidate['content'] as Map<String, dynamic>?;
          if (content == null) continue;

          final parts = content['parts'] as List<dynamic>?;
          if (parts == null) continue;

          for (final part in parts) {
            final partMap = part as Map<String, dynamic>;

            // Text content.
            final text = partMap['text'] as String?;
            if (text != null) {
              yield text;
              continue;
            }

            // Function call.
            final functionCall =
                partMap['functionCall'] as Map<String, dynamic>?;
            if (functionCall != null) {
              final name = functionCall['name'] as String? ?? '';
              final args = functionCall['args'] as Map<String, dynamic>? ??
                  <String, dynamic>{};
              final toolJson = jsonEncode({
                'id': 'gemini_${DateTime.now().millisecondsSinceEpoch}',
                'name': name,
                'input': args,
              });
              yield '__TOOL_USE__$toolJson';
            }
          }
        } on FormatException {
          continue;
        }
      }
    }
  }
}
