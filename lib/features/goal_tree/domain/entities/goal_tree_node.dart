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

  /// Total number of tasks in this subtree (including this node).
  int get totalTasks =>
      1 + children.fold(0, (sum, c) => sum + c.totalTasks);

  /// Number of completed tasks in this subtree (including this node).
  int get completedTasks =>
      (task.status == TaskStatus.done ? 1 : 0) +
      children.fold(0, (sum, c) => sum + c.completedTasks);
}
