import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focusflow/features/pomodoro/presentation/widgets/session_progress.dart';

void main() {
  Widget buildSubject({
    int totalSessions = 4,
    int completedSessions = 2,
    int currentSession = 3,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SessionProgress(
          totalSessions: totalSessions,
          completedSessions: completedSessions,
          currentSession: currentSession,
        ),
      ),
    );
  }

  group('SessionProgress', () {
    testWidgets('renders correct number of dots', (tester) async {
      await tester.pumpWidget(buildSubject(totalSessions: 4));

      // Each session dot is an AnimatedContainer inside a Padding.
      final containers = find.byType(AnimatedContainer);
      expect(containers, findsNWidgets(4));
    });

    testWidgets('renders 6 dots when totalSessions is 6', (tester) async {
      await tester.pumpWidget(buildSubject(
        totalSessions: 6,
        completedSessions: 0,
        currentSession: 1,
      ));

      expect(find.byType(AnimatedContainer), findsNWidgets(6));
    });

    testWidgets('completed sessions are filled with primary color',
        (tester) async {
      await tester.pumpWidget(buildSubject(
        totalSessions: 4,
        completedSessions: 2,
        currentSession: 3,
      ));

      final context = tester.element(find.byType(SessionProgress));
      final primaryColor = Theme.of(context).colorScheme.primary;

      // The first two dots (index 0,1) should be completed and filled.
      final containers = tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .toList();

      // Completed dots have their fill color set to primary.
      final firstDotDecoration = containers[0].decoration as BoxDecoration?;
      expect(firstDotDecoration?.color, equals(primaryColor));

      final secondDotDecoration = containers[1].decoration as BoxDecoration?;
      expect(secondDotDecoration?.color, equals(primaryColor));
    });

    testWidgets('current session is highlighted with larger size',
        (tester) async {
      await tester.pumpWidget(buildSubject(
        totalSessions: 4,
        completedSessions: 2,
        currentSession: 3,
      ));

      final containers = tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .toList();

      // Current session (index 2) should be 14x14 (larger).
      final currentConstraints = containers[2].constraints;
      expect(currentConstraints, isNull); // Size is set via width/height.
      // Check via the decoration or widget properties - the current dot is
      // 14x14 and non-current ones are 10x10.
      // AnimatedContainer doesn't expose width/height directly on the widget,
      // so we verify via the BoxConstraints derived from the rendered widget.
      final currentSize = tester
          .getSize(find.byType(AnimatedContainer).at(2));
      final otherSize = tester
          .getSize(find.byType(AnimatedContainer).at(3));

      // Current session dot should be larger than a non-current, non-completed dot.
      expect(currentSize.width, greaterThan(otherSize.width));
      expect(currentSize.height, greaterThan(otherSize.height));
    });

    testWidgets('incomplete future sessions have transparent fill',
        (tester) async {
      await tester.pumpWidget(buildSubject(
        totalSessions: 4,
        completedSessions: 1,
        currentSession: 2,
      ));

      final containers = tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .toList();

      // Index 2 and 3 are future incomplete sessions.
      final futureDecoration = containers[2].decoration as BoxDecoration?;
      expect(futureDecoration?.color, equals(Colors.transparent));

      final lastDecoration = containers[3].decoration as BoxDecoration?;
      expect(lastDecoration?.color, equals(Colors.transparent));
    });
  });
}
