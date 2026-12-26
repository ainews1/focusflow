import 'package:dio/dio.dart';

import 'llm_http.dart';
import 'llm_provider.dart';

/// Gemini via `streamGenerateContent`.
class GoogleProvider implements LlmProvider {
  GoogleProvider({required Dio dio, required String apiKey})
      : _dio = dio,
        _apiKey = apiKey;

  final Dio _dio;
  final String _apiKey;

  static const _base = 'https://generativelanguage.googleapis.com/v1beta';

  Map<String, String> get _headers => {'x-goog-api-key': _apiKey};

  static List<Map<String, dynamic>> buildContents(List<LlmTurn> history) {
    return [
      for (final turn in history)
        switch (turn) {
          UserTurn(:final text) => {
              'role': 'user',
              'parts': [
                {'text': text},
              ],
            },
          AssistantTurn(:final text, :final toolCalls, :final raw) => {
              'role': 'model',
              'parts': raw ??
                  [
                    if (text.isNotEmpty) {'text': text},
                    for (final c in toolCalls)
                      {
                        'functionCall': {'name': c.name, 'args': c.arguments},
                      },
                  ],
            },
          ToolResultsTurn(:final results) => {
              'role': 'user',
              'parts': [
                for (final r in results)
                  {
                    'functionResponse': {
                      'name': r.name,
                      'response': {
                        if (r.isError) 'error': r.content,
                        if (!r.isError) 'result': r.content,
                      },
                    },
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
      '$_base/models/${request.model}:streamGenerateContent?alt=sse',
      headers: _headers,
      body: {
        'contents': buildContents(request.history),
        'systemInstruction': {
          'parts': [
            {'text': request.system},
          ],
        },
        'generationConfig': {'maxOutputTokens': request.maxTokens},
        if (request.tools.isNotEmpty)
          'tools': [
            {
              'functionDeclarations': [
                for (final t in request.tools)
                  {
                    'name': t.name,
                    'description': t.description,
                    // Gemini rejects an object schema with no properties.
                    if ((t.schema['properties'] as Map?)?.isNotEmpty ?? false)
                      'parameters': t.schema,
                  },
              ],
            },
          ],
      },
    );

    final parts = <Map<String, dynamic>>[];
    final calls = <LlmToolCall>[];
    final text = StringBuffer();
    String? finishReason;
    final stamp = DateTime.now().microsecondsSinceEpoch;

    await for (final event in sseEvents(lines)) {
      if (event['error'] case final Map<dynamic, dynamic> error) {
        throw LlmException('${error['message'] ?? 'Gemini error'}');
      }
      final candidates = event['candidates'] as List?;
      if (candidates == null || candidates.isEmpty) continue;
      final candidate = candidates.first as Map<String, dynamic>;
      finishReason = candidate['finishReason'] as String? ?? finishReason;
      final content = candidate['content'] as Map<String, dynamic>?;

      for (final raw in (content?['parts'] as List?) ?? const []) {
        final part = Map<String, dynamic>.from(raw as Map);
        parts.add(part);
        final delta = part['text'] as String?;
        if (delta != null && part['thought'] != true && delta.isNotEmpty) {
          text.write(delta);
          yield LlmTextDelta(delta);
        }
        if (part['functionCall'] case final Map<dynamic, dynamic> call) {
          calls.add(
            LlmToolCall(
              id: call['id'] as String? ?? 'gemini_${stamp}_${calls.length}',
              name: call['name'] as String,
              arguments: decodeArguments(call['args']),
            ),
          );
        }
      }
    }

    if (finishReason == null) {
      throw const LlmException('The reply was cut off. Please try again.');
    }
    if (finishReason != 'STOP' && finishReason != 'MAX_TOKENS') {
      throw LlmException('Gemini stopped early: $finishReason');
    }

    yield LlmCompleted(
      AssistantTurn(text: text.toString(), toolCalls: calls, raw: parts),
      truncated: finishReason == 'MAX_TOKENS',
    );
  }

  @override
  Future<List<String>> listModels() async {
    final json = await getJson(
      _dio,
      '$_base/models?pageSize=200',
      headers: _headers,
    );
    return [
      for (final m in json['models'] as List)
        if (((m as Map)['supportedGenerationMethods'] as List?)
                ?.contains('generateContent') ??
            false)
          (m['name'] as String).replaceFirst('models/', ''),
    ]..sort();
  }
}
