import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';
import 'package:focusflow/features/agent_chat/presentation/widgets/chat_bubble.dart';

void main() {
  final now = DateTime.now();

  ChatMessage makeMessage({
    String id = 'msg-1',
    ChatRole role = ChatRole.user,
    String content = 'Hello there',
    bool isStreaming = false,
    AgentFunctionCall? functionCall,
    String? functionResult,
  }) {
    return ChatMessage(
      id: id,
      role: role,
      content: content,
      isStreaming: isStreaming,
      functionCall: functionCall,
      functionResult: functionResult,
      createdAt: now,
    );
  }

  Widget buildSubject({
    required ChatMessage message,
    void Function(AgentFunctionCall)? onActionTap,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: ChatBubble(
          message: message,
          onActionTap: onActionTap,
        ),
      ),
    );
  }

  group('ChatBubble', () {
    // A remote image is fetched without a tap, so its URL could leak data.
    testWidgets('never loads images from a reply', (tester) async {
      await tester.pumpWidget(
        buildSubject(
          message: makeMessage(
            role: ChatRole.assistant,
            content: 'Hi ![chart](https://evil.example/?q=my-tasks)',
          ),
        ),
      );

      expect(find.byType(Image), findsNothing);
      expect(find.textContaining('chart'), findsOneWidget);
    });

    testWidgets('user message is right-aligned', (tester) async {
      await tester.pumpWidget(buildSubject(
        message: makeMessage(role: ChatRole.user),
      ));

      final column = tester.widget<Column>(
        find.descendant(
          of: find.byType(ChatBubble),
          matching: find.byType(Column),
        ),
      );
      expect(column.crossAxisAlignment, CrossAxisAlignment.end);
    });

    testWidgets('assistant message is left-aligned', (tester) async {
      await tester.pumpWidget(buildSubject(
        message: makeMessage(role: ChatRole.assistant),
      ));

      final column = tester.widget<Column>(
        find
            .descendant(
              of: find.byType(ChatBubble),
              matching: find.byType(Column),
            )
            .first,
      );
      expect(column.crossAxisAlignment, CrossAxisAlignment.start);
    });

    testWidgets('user bubble has primary color background', (tester) async {
      await tester.pumpWidget(buildSubject(
        message: makeMessage(role: ChatRole.user, content: 'Hi'),
      ));

      final context = tester.element(find.byType(ChatBubble));
      final primaryColor = Theme.of(context).colorScheme.primary;

      // Find the Container that has the bubble decoration.
      final containers =
          tester.widgetList<Container>(find.byType(Container)).where((c) {
        final decoration = c.decoration;
        if (decoration is BoxDecoration) {
          return decoration.color == primaryColor;
        }
        return false;
      });
      expect(containers, isNotEmpty);
    });

    testWidgets('assistant bubble has surfaceContainerHighest color',
        (tester) async {
      await tester.pumpWidget(buildSubject(
        message: makeMessage(role: ChatRole.assistant, content: 'Hello'),
      ));

      final context = tester.element(find.byType(ChatBubble));
      final surfaceColor =
          Theme.of(context).colorScheme.surfaceContainerHighest;

      final containers =
          tester.widgetList<Container>(find.byType(Container)).where((c) {
        final decoration = c.decoration;
        if (decoration is BoxDecoration) {
          return decoration.color == surfaceColor;
        }
        return false;
      });
      expect(containers, isNotEmpty);
    });

    testWidgets('shows content text', (tester) async {
      await tester.pumpWidget(buildSubject(
        message: makeMessage(content: 'Hello world'),
      ));

      expect(find.text('Hello world'), findsOneWidget);
    });

    testWidgets('shows typing indicator when streaming with empty content',
        (tester) async {
      await tester.pumpWidget(buildSubject(
        message: makeMessage(
          role: ChatRole.assistant,
          content: '',
          isStreaming: true,
        ),
      ));
      await tester.pump();

      // The typing indicator renders 3 small circle containers inside Opacity
      // widgets. We can check for the presence of multiple Opacity widgets.
      // The _TypingIndicator renders a Row with 3 dot children.
      final opacityWidgets = find.byType(Opacity);
      expect(opacityWidgets, findsNWidgets(3));
    });

    testWidgets('function result messages render as SizedBox.shrink',
        (tester) async {
      await tester.pumpWidget(buildSubject(
        message: makeMessage(
          role: ChatRole.assistant,
          content: '',
          functionResult: '{"ok": true}',
        ),
      ));

      // Should render SizedBox.shrink (no visible content).
      expect(find.byType(SizedBox), findsOneWidget);
    });
  });
}
