import 'package:flutter_test/flutter_test.dart';

import 'package:focusflow/features/agent_chat/data/datasources/providers/llm_provider.dart';
import 'package:focusflow/features/agent_chat/data/datasources/providers/llm_provider_factory.dart';

import 'fake_dio.dart';

const _tool = LlmTool(
  name: 'create_task',
  description: 'Create a task',
  schema: {
    'type': 'object',
    'properties': {
      'title': {'type': 'string'},
    },
  },
);

const _request = LlmRequest(
  model: 'm',
  system: 's',
  history: [UserTurn('hi')],
  tools: [_tool],
);

Future<(String, LlmCompleted)> _run(
  LlmProviderType type,
  FakeAdapter adapter, [
  LlmRequest request = _request,
]) async {
  final events = await createLlmProvider(
    type,
    dio: fakeDio(adapter),
    apiKey: 'k',
  ).stream(request).toList();
  return (
    events.whereType<LlmTextDelta>().map((e) => e.text).join(),
    events.last as LlmCompleted,
  );
}

void _expectCalls(LlmCompleted done) {
  expect(done.turn.toolCalls.map((c) => c.name), [
    'create_task',
    'create_task',
  ]);
  expect(done.turn.toolCalls.map((c) => c.arguments['title']), ['a', 'ö']);
}

void main() {
  test('Anthropic: parallel tool calls and thinking are replayed', () async {
    Map<String, dynamic> start(int i, Map<String, dynamic> block) =>
        {'type': 'content_block_start', 'index': i, 'content_block': block};
    Map<String, dynamic> delta(int i, Map<String, dynamic> d) =>
        {'type': 'content_block_delta', 'index': i, 'delta': d};
    Map<String, dynamic> stop(int i) =>
        {'type': 'content_block_stop', 'index': i};

    final adapter = FakeAdapter([
      sse([
        start(0, {'type': 'thinking', 'thinking': ''}),
        delta(0, {'type': 'thinking_delta', 'thinking': 'hm'}),
        delta(0, {'type': 'signature_delta', 'signature': 'sig'}),
        stop(0),
        start(1, {'type': 'text', 'text': ''}),
        delta(1, {'type': 'text_delta', 'text': 'Gerai, ačiū'}),
        stop(1),
        start(2, {'type': 'tool_use', 'id': 't1', 'name': 'create_task'}),
        delta(2, {'type': 'input_json_delta', 'partial_json': '{"title":'}),
        delta(2, {'type': 'input_json_delta', 'partial_json': '"a"}'}),
        stop(2),
        start(3, {'type': 'tool_use', 'id': 't2', 'name': 'create_task'}),
        delta(3, {'type': 'input_json_delta', 'partial_json': '{"title":"ö"}'}),
        stop(3),
        {
          'type': 'message_delta',
          'delta': {'stop_reason': 'tool_use'},
        },
      ]),
    ]);

    final (text, done) = await _run(LlmProviderType.anthropic, adapter);

    expect(text, 'Gerai, ačiū');
    _expectCalls(done);
    final raw = done.turn.raw! as List;
    expect(raw.first, {
      'type': 'thinking',
      'thinking': 'hm',
      'signature': 'sig',
    });
  });

  test('OpenAI: uses the Responses API and keeps reasoning items', () async {
    Map<String, dynamic> call(String id, String title) => {
          'type': 'response.output_item.done',
          'item': {
            'type': 'function_call',
            'call_id': id,
            'name': 'create_task',
            'arguments': '{"title":"$title"}',
          },
        };
    final adapter = FakeAdapter([
      sse([
        {
          'type': 'response.output_item.done',
          'item': {'type': 'reasoning', 'encrypted_content': 'x'},
        },
        {'type': 'response.output_text.delta', 'delta': 'ok'},
        call('c1', 'a'),
        call('c2', 'ö'),
        {'type': 'response.completed'},
      ]),
    ]);

    final (text, done) = await _run(LlmProviderType.openai, adapter);

    expect(adapter.uris.single.path, '/v1/responses');
    expect(text, 'ok');
    _expectCalls(done);
    expect((done.turn.raw! as List).length, 3);
  });

  test('Chat Completions: assembles fragmented tool calls', () async {
    Map<String, dynamic> chunk(Map<String, dynamic> delta, [String? finish]) =>
        {
          'choices': [
            {'delta': delta, 'finish_reason': finish},
          ],
        };
    Map<String, dynamic> part(int i, String args, {String? id}) => {
          'index': i,
          if (id != null) 'id': id,
          'function': {
            if (id != null) 'name': 'create_task',
            'arguments': args
          },
        };
    final adapter = FakeAdapter([
      sse([
        chunk({
          'tool_calls': [part(0, '{"title":', id: 'x')],
        }),
        chunk({
          'tool_calls': [part(0, '"a"}'), part(1, '{"title":"ö"}', id: 'y')],
        }),
        chunk({}, 'tool_calls'),
      ]),
    ]);

    final (_, done) = await _run(LlmProviderType.groq, adapter);

    _expectCalls(done);
  });

  test('Mistral gets nine-character tool call IDs', () async {
    final adapter = FakeAdapter([
      sse([
        {
          'choices': [
            {
              'delta': {'content': 'ok'},
              'finish_reason': 'stop',
            },
          ],
        },
      ]),
    ]);

    await _run(
      LlmProviderType.mistral,
      adapter,
      const LlmRequest(
        model: 'm',
        system: 's',
        history: [
          UserTurn('hi'),
          AssistantTurn(
            toolCalls: [
              LlmToolCall(id: 'toolu_01ABCDEF', name: 'x', arguments: {}),
            ],
          ),
          ToolResultsTurn([
            LlmToolResult(callId: 'toolu_01ABCDEF', name: 'x', content: 'y'),
          ]),
        ],
      ),
    );

    final messages = adapter.requests.single['messages'] as List;
    final id = ((messages[2] as Map)['tool_calls'] as List).first as Map;
    expect((id['id'] as String).length, 9);
    expect((messages[3] as Map)['tool_call_id'], id['id']);
  });

  test('Gemini: keeps thought signatures for replay', () async {
    Map<String, dynamic> part(String title) => {
          'functionCall': {
            'name': 'create_task',
            'args': {'title': title},
          },
          if (title == 'a') 'thoughtSignature': 'sig',
        };
    final adapter = FakeAdapter([
      sse([
        {
          'candidates': [
            {
              'content': {
                'parts': [part('a'), part('ö')],
              },
              'finishReason': 'STOP',
            },
          ],
        },
      ]),
    ]);

    final (_, done) = await _run(LlmProviderType.google, adapter);

    _expectCalls(done);
    expect(done.turn.toolCalls.map((c) => c.id).toSet(), hasLength(2));
    expect(((done.turn.raw! as List).first as Map)['thoughtSignature'], 'sig');
    expect(adapter.uris.single.query, isNot(contains('key=')));
  });

  test('API errors surface the provider message', () async {
    final adapter = FakeAdapter(
      ['{"error":{"message":"bad key"}}'],
      status: 401,
    );

    await expectLater(
      _run(LlmProviderType.anthropic, adapter),
      throwsA(
        isA<LlmException>()
            .having((e) => e.message, 'message', contains('bad key')),
      ),
    );
  });

  test('a stream that ends early is an error, not an answer', () async {
    final adapter = FakeAdapter([
      sse([
        {'type': 'response.output_text.delta', 'delta': 'half'},
      ]),
    ]);

    await expectLater(
      _run(LlmProviderType.openai, adapter),
      throwsA(isA<LlmException>()),
    );
  });
}
