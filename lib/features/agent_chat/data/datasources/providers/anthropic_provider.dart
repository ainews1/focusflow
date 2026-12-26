import 'package:dio/dio.dart';

import 'llm_http.dart';
import 'llm_provider.dart';

/// Claude via the Messages API.
class AnthropicProvider implements LlmProvider {
  AnthropicProvider({required Dio dio, required String apiKey})
      : _dio = dio,
        _apiKey = apiKey;

  final Dio _dio;
  final String _apiKey;

  static const _base = 'https://api.anthropic.com/v1';

  Map<String, String> get _headers => {
        'x-api-key': _apiKey,
        'anthropic-version': '2023-06-01',
      };

  static List<Map<String, dynamic>> buildMessages(List<LlmTurn> history) {
    return [
      for (final turn in history)
        switch (turn) {
          UserTurn(:final text) => {'role': 'user', 'content': text},
          AssistantTurn(:final text, :final toolCalls, :final raw) => {
              'role': 'assistant',
              'content': raw ??
                  [
                    if (text.isNotEmpty) {'type': 'text', 'text': text},
                    for (final c in toolCalls)
                      {
                        'type': 'tool_use',
                        'id': c.id,
                        'name': c.name,
                        'input': c.arguments,
                      },
                  ],
            },
          ToolResultsTurn(:final results) => {
              'role': 'user',
              'content': [
                for (final r in results)
                  {
                    'type': 'tool_result',
                    'tool_use_id': r.callId,
                    'content': r.content,
                    if (r.isError) 'is_error': true,
                  },
              ],
            },
        },
    ];
  }

  @override
  Stream<LlmEvent> stream(LlmRequest request) async* {
    final lines = postLines(
      _dio,
      '$_base/messages',
      headers: _headers,
      body: {
        'model': request.model,
        'max_tokens': request.maxTokens,
        'system': request.system,
        'messages': buildMessages(request.history),
        'stream': true,
        if (request.tools.isNotEmpty)
          'tools': [
            for (final t in request.tools)
              {
                'name': t.name,
                'description': t.description,
                'input_schema': t.schema,
              },
          ],
      },
    );

    // Content blocks are rebuilt exactly so thinking blocks and their
    // signatures can be sent back during a tool loop.
    final blocks = <int, Map<String, dynamic>>{};
    final partialJson = <int, StringBuffer>{};
    String? stopReason;

    await for (final event in sseEvents(lines)) {
      switch (event['type']) {
        case 'content_block_start':
          blocks[event['index'] as int] = Map<String, dynamic>.from(
            event['content_block'] as Map,
          );
        case 'content_block_delta':
          final index = event['index'] as int;
          final block = blocks[index];
          final delta = event['delta'] as Map<String, dynamic>;
          if (block == null) continue;
          switch (delta['type']) {
            case 'text_delta':
              final text = delta['text'] as String;
              block['text'] = '${block['text'] ?? ''}$text';
              yield LlmTextDelta(text);
            case 'thinking_delta':
              block['thinking'] =
                  '${block['thinking'] ?? ''}${delta['thinking']}';
            case 'signature_delta':
              block['signature'] =
                  '${block['signature'] ?? ''}${delta['signature']}';
            case 'input_json_delta':
              partialJson
                  .putIfAbsent(index, StringBuffer.new)
                  .write(delta['partial_json']);
          }
        case 'content_block_stop':
          final index = event['index'] as int;
          if (blocks[index]?['type'] == 'tool_use') {
            blocks[index]!['input'] =
                decodeArguments(partialJson[index]?.toString());
          }
        case 'message_delta':
          stopReason =
              (event['delta'] as Map?)?['stop_reason'] as String? ?? stopReason;
        case 'error':
          final error = event['error'] as Map?;
          throw LlmException('${error?['message'] ?? 'Anthropic error'}');
      }
    }

    if (stopReason == null) {
      throw const LlmException('The reply was cut off. Please try again.');
    }
    if (stopReason == 'refusal') {
      throw const LlmException('The model declined to answer that request.');
    }

    final ordered = [for (final i in blocks.keys.toList()..sort()) blocks[i]!];
    yield LlmCompleted(
      AssistantTurn(
        text: [
          for (final b in ordered)
            if (b['type'] == 'text') b['text'] as String? ?? '',
        ].join(),
        toolCalls: [
          for (final b in ordered)
            if (b['type'] == 'tool_use')
              LlmToolCall(
                id: b['id'] as String,
                name: b['name'] as String,
                arguments: Map<String, dynamic>.from(b['input'] as Map),
              ),
        ],
        raw: ordered,
      ),
      truncated: stopReason == 'max_tokens',
    );
  }

  @override
  Future<List<String>> listModels() async {
    final json = await getJson(
      _dio,
      '$_base/models?limit=100',
      headers: _headers,
    );
    return [for (final m in json['data'] as List) (m as Map)['id'] as String];
  }
}
