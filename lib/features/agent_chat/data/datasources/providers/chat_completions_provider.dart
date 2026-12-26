import 'dart:convert';

import 'package:dio/dio.dart';

import 'llm_http.dart';
import 'llm_provider.dart';

/// Any OpenAI-compatible Chat Completions endpoint: Mistral, OpenRouter, Groq
/// and Ollama.
class ChatCompletionsProvider implements LlmProvider {
  ChatCompletionsProvider({
    required Dio dio,
    required this.baseUrl,
    this.apiKey,
    this.extraHeaders = const {},
    this.shortToolIds = false,
  }) : _dio = dio;

  final Dio _dio;
  final String baseUrl;
  final String? apiKey;
  final Map<String, String> extraHeaders;

  /// Mistral only accepts tool call IDs of exactly nine alphanumerics.
  final bool shortToolIds;

  Map<String, String> get _headers => {
        if (apiKey != null && apiKey!.isNotEmpty)
          'authorization': 'Bearer $apiKey',
        ...extraHeaders,
      };

  List<Map<String, dynamic>> buildMessages(
    String system,
    List<LlmTurn> history,
  ) {
    final ids = <String, String>{};
    String id(String original) => shortToolIds
        ? ids.putIfAbsent(
            original,
            () => 'call${ids.length.toString().padLeft(5, '0')}',
          )
        : original;

    final messages = <Map<String, dynamic>>[
      {'role': 'system', 'content': system},
    ];
    for (final turn in history) {
      switch (turn) {
        case UserTurn(:final text):
          messages.add({'role': 'user', 'content': text});
        case AssistantTurn(:final text, :final toolCalls, :final raw):
          messages.add({
            'role': 'assistant',
            'content': text,
            if (toolCalls.isNotEmpty)
              'tool_calls': [
                for (final c in toolCalls)
                  {
                    'id': id(c.id),
                    'type': 'function',
                    'function': {
                      'name': c.name,
                      'arguments': jsonEncode(c.arguments),
                    },
                  },
              ],
            if (raw is List && raw.isNotEmpty) 'reasoning_details': raw,
          });
        case ToolResultsTurn(:final results):
          for (final r in results) {
            messages.add({
              'role': 'tool',
              'tool_call_id': id(r.callId),
              'content': r.content,
            });
          }
      }
    }
    return messages;
  }

  @override
  Stream<LlmEvent> stream(LlmRequest request) async* {
    final lines = postLines(
      _dio,
      '$baseUrl/chat/completions',
      headers: _headers,
      body: {
        'model': request.model,
        'messages': buildMessages(request.system, request.history),
        'max_tokens': request.maxTokens,
        'stream': true,
        if (request.tools.isNotEmpty)
          'tools': [
            for (final t in request.tools)
              {
                'type': 'function',
                'function': {
                  'name': t.name,
                  'description': t.description,
                  'parameters': t.schema,
                },
              },
          ],
      },
    );

    final text = StringBuffer();
    final calls = <int, ({String? id, String name, StringBuffer args})>{};
    // Opaque reasoning payloads (OpenRouter) that must be echoed back.
    final reasoning = <String, Map<String, dynamic>>{};
    String? finishReason;

    await for (final event in sseEvents(lines)) {
      if (event['error'] case final Map<dynamic, dynamic> error) {
        throw LlmException('${error['message'] ?? 'Provider error'}');
      }
      final choices = event['choices'] as List?;
      if (choices == null || choices.isEmpty) continue;
      final choice = choices.first as Map<String, dynamic>;
      finishReason = choice['finish_reason'] as String? ?? finishReason;
      final delta = choice['delta'] as Map<String, dynamic>?;
      if (delta == null) continue;

      final content = delta['content'];
      if (content is String && content.isNotEmpty) {
        text.write(content);
        yield LlmTextDelta(content);
      }

      for (final detail in (delta['reasoning_details'] as List?) ?? const []) {
        final map = Map<String, dynamic>.from(detail as Map);
        final key = '${map['type']}-${map['index'] ?? reasoning.length}';
        final existing = reasoning[key];
        if (existing == null) {
          reasoning[key] = map;
          continue;
        }
        for (final entry in map.entries) {
          if (const {'text', 'summary', 'data'}.contains(entry.key)) {
            existing[entry.key] =
                '${existing[entry.key] ?? ''}${entry.value ?? ''}';
          } else if (entry.value != null) {
            existing[entry.key] = entry.value;
          }
        }
      }

      var position = 0;
      for (final raw in (delta['tool_calls'] as List?) ?? const []) {
        final call = raw as Map<String, dynamic>;
        final index = call['index'] as int? ?? position++;
        final function = call['function'] as Map<String, dynamic>?;
        final previous = calls[index];
        final args = previous?.args ?? StringBuffer();
        final fragment = function?['arguments'];
        if (fragment is String) args.write(fragment);
        if (fragment is Map) args.write(jsonEncode(fragment));
        final name = function?['name'] as String?;
        calls[index] = (
          id: call['id'] as String? ?? previous?.id,
          name: (name != null && name.isNotEmpty) ? name : previous?.name ?? '',
          args: args,
        );
      }
    }

    if (finishReason == null) {
      throw const LlmException('The reply was cut off. Please try again.');
    }

    final stamp = DateTime.now().microsecondsSinceEpoch;
    yield LlmCompleted(
      AssistantTurn(
        text: text.toString(),
        toolCalls: [
          for (final index in calls.keys.toList()..sort())
            LlmToolCall(
              id: calls[index]!.id ?? 'call_${stamp}_$index',
              name: calls[index]!.name,
              arguments: decodeArguments(calls[index]!.args.toString()),
            ),
        ],
        raw: reasoning.isEmpty ? null : reasoning.values.toList(),
      ),
      truncated: finishReason == 'length',
    );
  }

  @override
  Future<List<String>> listModels() async {
    final json = await getJson(_dio, '$baseUrl/models', headers: _headers);
    return [
      for (final m in (json['data'] as List?) ?? const [])
        (m as Map)['id'] as String,
    ]..sort();
  }
}
