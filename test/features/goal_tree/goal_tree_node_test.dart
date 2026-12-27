import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/features/goal_tree/domain/entities/goal_tree_node.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';

GoalTreeNode _node(TaskStatus status,
        [List<GoalTreeNode> children = const []]) =>
    GoalTreeNode(
      task: TaskEntity(
        id: 'id',
        title: 'title',
        priority: Priority.medium,
        status: status,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
      children: children,
    );

void main() {
  test('a goal does not count itself among its steps', () {
    final goal = _node(TaskStatus.inProgress, [
      _node(TaskStatus.done),
      _node(TaskStatus.todo, [_node(TaskStatus.done), _node(TaskStatus.todo)]),
    ]);
    expect(goal.totalTasks, 4);
    expect(goal.completedTasks, 2);
  });
}
