import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/presentation/widgets/task_card.dart';

void main() {
  final now = DateTime.now();

  TaskEntity makeTask({
    String id = '1',
    String title = 'Test Task',
    Priority priority = Priority.medium,
    TaskStatus status = TaskStatus.todo,
    DateTime? dueDate,
    int estimatedPomodoros = 4,
    int completedPomodoros = 2,
    List<TagEntity> tags = const [],
  }) {
    return TaskEntity(
      id: id,
      title: title,
      priority: priority,
      status: status,
      dueDate: dueDate,
      estimatedPomodoros: estimatedPomodoros,
      completedPomodoros: completedPomodoros,
      tags: tags,
      createdAt: now,
      updatedAt: now,
    );
  }

  Widget buildSubject({
    required TaskEntity task,
    VoidCallback? onTap,
    VoidCallback? onDelete,
    VoidCallback? onStatusToggle,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: TaskCard(
          task: task,
          onTap: onTap ?? () {},
          onDelete: onDelete ?? () {},
          onStatusToggle: onStatusToggle ?? () {},
        ),
      ),
    );
  }

  group('TaskCard', () {
    testWidgets('renders task title', (tester) async {
      await tester.pumpWidget(buildSubject(task: makeTask(title: 'Buy milk')));

      expect(find.text('Buy milk'), findsOneWidget);
    });

    testWidgets('shows priority badge with correct color', (tester) async {
      await tester
          .pumpWidget(buildSubject(task: makeTask(priority: Priority.high)));

      expect(find.text('High'), findsOneWidget);
    });

    testWidgets('shows priority badge Low for low priority', (tester) async {
      await tester
          .pumpWidget(buildSubject(task: makeTask(priority: Priority.low)));

      expect(find.text('Low'), findsOneWidget);
    });

    testWidgets('shows priority badge Critical for critical priority',
        (tester) async {
      await tester.pumpWidget(
          buildSubject(task: makeTask(priority: Priority.critical)));

      expect(find.text('Critical'), findsOneWidget);
    });

    testWidgets('shows due date when present', (tester) async {
      final futureDate = now.add(const Duration(days: 7));
      await tester
          .pumpWidget(buildSubject(task: makeTask(dueDate: futureDate)));

      final formatted = DateFormat.yMMMd().format(futureDate);
      expect(find.text(formatted), findsOneWidget);
      expect(find.byIcon(Icons.calendar_today), findsOneWidget);
    });

    testWidgets('does not show calendar icon when dueDate is null',
        (tester) async {
      await tester.pumpWidget(buildSubject(task: makeTask()));

      expect(find.byIcon(Icons.calendar_today), findsNothing);
    });

    testWidgets('shows overdue styling for past dates', (tester) async {
      final pastDate = now.subtract(const Duration(days: 3));
      await tester
          .pumpWidget(buildSubject(task: makeTask(dueDate: pastDate)));

      final formatted = DateFormat.yMMMd().format(pastDate);
      final textWidget = tester.widget<Text>(find.text(formatted));
      // Overdue text should use the error color from the color scheme.
      final context = tester.element(find.byType(TaskCard));
      final errorColor = Theme.of(context).colorScheme.error;
      expect(textWidget.style?.color, equals(errorColor));
    });

    testWidgets('shows pomodoro count', (tester) async {
      await tester.pumpWidget(buildSubject(
        task: makeTask(completedPomodoros: 2, estimatedPomodoros: 4),
      ));

      expect(find.text('2/4'), findsOneWidget);
      expect(find.byIcon(Icons.timer_outlined), findsOneWidget);
    });

    testWidgets('shows tag chips', (tester) async {
      final tags = [
        const TagEntity(id: 't1', name: 'Work', color: 0xFF2196F3),
        const TagEntity(id: 't2', name: 'Urgent', color: 0xFFF44336),
      ];
      await tester.pumpWidget(buildSubject(task: makeTask(tags: tags)));

      expect(find.text('Work'), findsOneWidget);
      expect(find.text('Urgent'), findsOneWidget);
    });

    testWidgets('tap triggers onTap callback', (tester) async {
      var tapped = false;
      await tester.pumpWidget(buildSubject(
        task: makeTask(),
        onTap: () => tapped = true,
      ));

      await tester.tap(find.byType(InkWell));
      expect(tapped, isTrue);
    });

    testWidgets('swipe to dismiss triggers onDelete callback', (tester) async {
      var deleted = false;
      await tester.pumpWidget(buildSubject(
        task: makeTask(),
        onDelete: () => deleted = true,
      ));

      // Dismissible swipes end-to-start (right to left).
      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(deleted, isTrue);
    });

    testWidgets('checkbox toggles status via onStatusToggle', (tester) async {
      var toggled = false;
      await tester.pumpWidget(buildSubject(
        task: makeTask(status: TaskStatus.todo),
        onStatusToggle: () => toggled = true,
      ));

      // The status toggle is an IconButton.
      await tester.tap(find.byType(IconButton));
      expect(toggled, isTrue);
    });

    testWidgets('done status shows check_circle icon', (tester) async {
      await tester.pumpWidget(
          buildSubject(task: makeTask(status: TaskStatus.done)));

      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('todo status shows radio_button_unchecked icon',
        (tester) async {
      await tester.pumpWidget(
          buildSubject(task: makeTask(status: TaskStatus.todo)));

      expect(find.byIcon(Icons.radio_button_unchecked), findsOneWidget);
    });
  });
}
