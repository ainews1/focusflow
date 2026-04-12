import 'package:focusflow/core/utils/typedefs.dart';
import 'package:focusflow/features/goal_tree/domain/entities/goal_tree_node.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/domain/repositories/task_repository.dart';

class GetAllGoalsUseCase {
  const GetAllGoalsUseCase(this._repository);
  final TaskRepository _repository;

  ResultFuture<List<TaskEntity>> call() => _repository.getAllGoals();
}

class GetChildTasksUseCase {
  const GetChildTasksUseCase(this._repository);
  final TaskRepository _repository;

  ResultFuture<List<TaskEntity>> call(String parentId) =>
      _repository.getChildTasks(parentId);
}

class BuildGoalTreeUseCase {
  const BuildGoalTreeUseCase(this._repository);
  final TaskRepository _repository;

  /// Recursively builds a GoalTreeNode from a root task.
  Future<GoalTreeNode> call(TaskEntity root) async {
    final result = await _repository.getChildTasks(root.id);
    final children = result.fold(
      (_) => <TaskEntity>[],
      (tasks) => tasks,
    );

    final childNodes = <GoalTreeNode>[];
    for (final child in children) {
      childNodes.add(await call(child));
    }

    return GoalTreeNode(task: root, children: childNodes);
  }
}
