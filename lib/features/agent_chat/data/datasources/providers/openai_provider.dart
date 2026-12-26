import 'dart:convert';

import 'package:dio/dio.dart';

import 'llm_http.dart';
import 'llm_provider.dart';

/// OpenAI via the Responses API, which current models require for tool use.
class OpenAiProvider implements LlmProvider {
  OpenAiProvider({required Dio dio, required String apiKey})
      : _dio = dio,
        _apiKey = apiKey;

  final Dio _dio;
  final String _apiKey;

  static const _base = 'https://api.openai.com/v1';

  Map<String, String> get _headers => {'authorization': 'Bearer $_apiKey'};

  static List<Object?> buildInput(List<LlmTurn> history) {
    final input = <Object?>[];
    for (final turn in history) {
      switch (turn) {
        case UserTurn(:final text):
          input.add({'role': 'user', 'content': text});
        case AssistantTurn(:final raw) when raw is List:
          input.addAll(raw);
        case AssistantTurn(:final text, :final toolCalls):
          if (text.isNotEmpty) {
            input.add({'role': 'assistant', 'content': text});
          }
          for (final c in toolCalls) {
            input.add({
              'type': 'function_call',
              'call_id': c.id,
              'name': c.name,
              'arguments': jsonEncode(c.arguments),
            });
          }
        case ToolResultsTurn(:final results):
          for (final r in results) {
            input.add({
              'type': 'function_call_output',
              'call_id': r.callId,
              'output': r.content,
            });
          }
      }
    }
    return input;
  }

  @override
  Stream<LlmEvent> stream(LlmRequest request) async* {
    final lines = postLines(
      _dio,
      '$_base/responses',
      headers: _headers,
      body: {
        'model': request.model,
        'instructions': request.system,
        'input': buildInput(request.history),
        'max_output_tokens': request.maxTokens,
        'stream': true,
        // Nothing is stored on OpenAI's side; reasoning is carried by us.
        'store': false,
        'include': ['reasoning.encrypted_content'],
        if (request.tools.isNotEmpty)
          'tools': [
            for (final t in request.tools)
              {
                'type': 'function',
                'name': t.name,
                'description': t.description,
                'parameters': t.schema,
                'strict': false,
              },
          ],
      },
    );

    final items = <Map<String, dynamic>>[];
    final text = StringBuffer();
    var finished = false;
    var truncated = false;

    await for (final event in sseEvents(lines)) {
      switch (event['type']) {
        case 'response.output_text.delta':
          final delta = event['delta'] as String;
          text.write(delta);
          yield LlmTextDelta(delta);
        case 'response.output_item.done':
          items.add(Map<String, dynamic>.from(event['item'] as Map));
        case 'response.completed':
          finished = true;
        case 'response.incomplete':
          finished = true;
          truncated = true;
        case 'response.failed':
          final error = (event['response'] as Map?)?['error'] as Map?;
          throw LlmException('${error?['message'] ?? 'OpenAI request failed'}');
        case 'error':
          throw LlmException('${event['message'] ?? 'OpenAI stream error'}');
      }
    }

    if (!finished) {
      throw const LlmException('The reply was cut off. Please try again.');
    }

    yield LlmCompleted(
      AssistantTurn(
        text: text.toString(),
        toolCalls: [
          for (final item in items)
            if (item['type'] == 'function_call')
              LlmToolCall(
                id: item['call_id'] as String,
                name: item['name'] as String,
                arguments: decodeArguments(item['arguments']),
              ),
        ],
        raw: items,
      ),
      truncated: truncated,
    );
  }

  @override
  Future<List<String>> listModels() async {
    final json = await getJson(_dio, '$_base/models', headers: _headers);
    final chat = RegExp(r'^(gpt-|o\d)');
    final other = RegExp('audio|realtime|transcribe|tts|image|search|embed');
    return [
      for (final m in json['data'] as List)
        if (chat.hasMatch((m as Map)['id'] as String) &&
            !other.hasMatch(m['id'] as String))
          m['id'] as String,
    ]..sort();
  }
}
