import 'package:focusflow/features/task/domain/entities/task_entity.dart';

class GoalTreeNode {
  const GoalTreeNode({
    required this.task,
    this.children = const [],
  });

  final TaskEntity task;
  final List<GoalTreeNode> children;

  /// Recursive progress: leaf nodes are 0 or 1, parents average their children.
  double get progress {
    if (children.isEmpty) {
      return task.status == TaskStatus.done ? 1.0 : 0.0;
    }
    return children.map((c) => c.progress).reduce((a, b) => a + b) /
        children.length;
  }

  /// Number of tasks below this node. The node itself is not one of its steps.
  int get totalTasks => children.fold(0, (sum, c) => sum + 1 + c.totalTasks);

  /// Number of completed tasks below this node.
  int get completedTasks => children.fold(
        0,
        (sum, c) =>
            sum + (c.task.status == TaskStatus.done ? 1 : 0) + c.completedTasks,
      );
}
