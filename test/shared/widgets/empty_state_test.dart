import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focusflow/shared/widgets/empty_state.dart';

void main() {
  Widget buildSubject({
    IconData icon = Icons.inbox_outlined,
    String title = 'No items',
    String? subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: EmptyState(
          icon: icon,
          title: title,
          subtitle: subtitle,
          actionLabel: actionLabel,
          onAction: onAction,
        ),
      ),
    );
  }

  group('EmptyState', () {
    testWidgets('renders icon, title, subtitle', (tester) async {
      await tester.pumpWidget(buildSubject(
        icon: Icons.task_alt,
        title: 'All done!',
        subtitle: 'Nothing left to do',
      ));

      expect(find.byIcon(Icons.task_alt), findsOneWidget);
      expect(find.text('All done!'), findsOneWidget);
      expect(find.text('Nothing left to do'), findsOneWidget);
    });

    testWidgets('renders icon and title without subtitle', (tester) async {
      await tester.pumpWidget(buildSubject(
        icon: Icons.inbox_outlined,
        title: 'Empty',
      ));

      expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
      expect(find.text('Empty'), findsOneWidget);
    });

    testWidgets('action button appears when actionLabel is provided',
        (tester) async {
      await tester.pumpWidget(buildSubject(
        actionLabel: 'Add Task',
        onAction: () {},
      ));

      expect(find.text('Add Task'), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
    });

    testWidgets('action button triggers callback', (tester) async {
      var pressed = false;
      await tester.pumpWidget(buildSubject(
        actionLabel: 'Create',
        onAction: () => pressed = true,
      ));

      await tester.tap(find.text('Create'));
      expect(pressed, isTrue);
    });

    testWidgets('no action button when actionLabel is null', (tester) async {
      await tester.pumpWidget(buildSubject());

      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('no action button when onAction is null', (tester) async {
      await tester.pumpWidget(buildSubject(
        actionLabel: 'Click me',
        onAction: null,
      ));

      // The widget requires both actionLabel and onAction to be non-null.
      expect(find.byType(FilledButton), findsNothing);
    });
  });
}
