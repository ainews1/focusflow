import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';
import 'package:focusflow/features/agent_chat/presentation/report_reply.dart';
import 'package:focusflow/features/agent_chat/presentation/widgets/chat_bubble.dart';

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.status);

  final int status;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString('{}', status);
  }

  @override
  void close({bool force = false}) {}
}

Widget _app(Widget home, [Locale locale = const Locale('en')]) => MaterialApp(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: appLocales,
      home: Scaffold(body: home),
    );

void main() {
  Future<void> send(_RecordingAdapter adapter, String reply) => sendReplyReport(
        Dio()..httpClientAdapter = adapter,
        url: 'https://form.example/x',
        reply: reply,
        note: 'rude',
        model: 'm',
      );

  test('a report holds only the reply, note and model', () async {
    final adapter = _RecordingAdapter(200);
    await send(adapter, 'a' * 6000);

    expect(adapter.request!.data, {
      'reply': 'a' * 5000,
      'note': 'rude',
      'model': 'm',
    });
  });

  test('a rejected report is an error', () {
    expect(
      send(_RecordingAdapter(422), 'a'),
      throwsA(isA<DioException>()),
    );
  });

  testWidgets('a failed report keeps the dialog and the note', (tester) async {
    await tester.pumpWidget(
      _app(ReportDialog(onSend: (_) async => throw Exception())),
    );
    await tester.enterText(find.byType(TextField), 'rude');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.text('rude'), findsOneWidget);
    expect(find.textContaining('Could not send'), findsOneWidget);
  });

  testWidgets('only finished assistant replies can be reported',
      (tester) async {
    var reported = 0;
    Future<void> pump(ChatRole role, {bool streaming = false}) =>
        tester.pumpWidget(
          _app(
            ChatBubble(
              message: ChatMessage(
                id: '1',
                role: role,
                content: 'Text',
                isStreaming: streaming,
                createdAt: DateTime(2026),
              ),
              onReport: () => reported++,
            ),
          ),
        );

    await pump(ChatRole.user);
    expect(find.byIcon(Icons.flag_outlined), findsNothing);
    await pump(ChatRole.assistant, streaming: true);
    expect(find.byIcon(Icons.flag_outlined), findsNothing);
    await pump(ChatRole.assistant);
    await tester.tap(find.byIcon(Icons.flag_outlined));
    expect(reported, 1);
  });

  for (final language in appLanguages) {
    testWidgets('the dialog fits a small phone in ${language.englishName}',
        (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(ReportDialog(onSend: (_) async {}), language.locale),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
