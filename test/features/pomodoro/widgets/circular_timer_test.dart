import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focusflow/app/theme/app_theme.dart';
import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';
import 'package:focusflow/features/pomodoro/presentation/widgets/circular_timer.dart';

void main() {
  Widget buildSubject({
    Duration remaining = const Duration(minutes: 14, seconds: 30),
    Duration total = const Duration(minutes: 25),
    TimerType type = TimerType.work,
    double size = 260,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: CircularTimer(
          remaining: remaining,
          total: total,
          type: type,
          size: size,
        ),
      ),
    );
  }

  group('CircularTimer', () {
    testWidgets('renders time remaining in MM:SS format', (tester) async {
      await tester.pumpWidget(buildSubject(
        remaining: const Duration(minutes: 14, seconds: 30),
      ));

      expect(find.text('14:30'), findsOneWidget);
    });

    testWidgets('renders time with leading zeros', (tester) async {
      await tester.pumpWidget(buildSubject(
        remaining: const Duration(minutes: 5, seconds: 3),
      ));

      expect(find.text('05:03'), findsOneWidget);
    });

    testWidgets('renders zero time as 00:00', (tester) async {
      await tester.pumpWidget(buildSubject(
        remaining: Duration.zero,
      ));

      expect(find.text('00:00'), findsOneWidget);
    });

    testWidgets('shows "Focus" label for work type', (tester) async {
      await tester.pumpWidget(buildSubject(type: TimerType.work));

      expect(find.text('Focus'), findsOneWidget);
    });

    testWidgets('shows "Short Break" label for shortBreak type',
        (tester) async {
      await tester.pumpWidget(buildSubject(type: TimerType.shortBreak));

      expect(find.text('Short Break'), findsOneWidget);
    });

    testWidgets('shows "Long Break" label for longBreak type', (tester) async {
      await tester.pumpWidget(buildSubject(type: TimerType.longBreak));

      expect(find.text('Long Break'), findsOneWidget);
    });

    testWidgets('CustomPainter is present', (tester) async {
      await tester.pumpWidget(buildSubject());

      expect(
        find.descendant(
          of: find.byType(CircularTimer),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
      );
    });

    testWidgets('work type uses primary color for label', (tester) async {
      await tester.pumpWidget(buildSubject(type: TimerType.work));

      final context = tester.element(find.byType(CircularTimer));
      final primaryColor = Theme.of(context).colorScheme.primary;

      final labelFinder = find.text('Focus');
      final labelWidget = tester.widget<Text>(labelFinder);
      expect(labelWidget.style?.color, equals(primaryColor));
    });

    testWidgets('shortBreak type uses green color for label', (tester) async {
      await tester.pumpWidget(buildSubject(type: TimerType.shortBreak));

      final labelFinder = find.text('Short Break');
      final labelWidget = tester.widget<Text>(labelFinder);
      expect(labelWidget.style?.color, equals(AppColors.success));
    });

    testWidgets('longBreak type uses blue color for label', (tester) async {
      await tester.pumpWidget(buildSubject(type: TimerType.longBreak));

      final labelFinder = find.text('Long Break');
      final labelWidget = tester.widget<Text>(labelFinder);
      expect(labelWidget.style?.color, equals(AppColors.priorityMedium));
    });
  });
}
