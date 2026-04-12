import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/features/goal_tree/domain/entities/goal_tree_node.dart';
import 'package:focusflow/features/goal_tree/domain/usecases/goal_usecases.dart';
import 'package:focusflow/features/goal_tree/presentation/states/goal_tree_state.dart';
import 'package:focusflow/features/task/domain/repositories/task_repository.dart';

part 'goal_tree_view_model.g.dart';

@Riverpod(dependencies: [getAllGoalsUseCase, buildGoalTreeUseCase])
class GoalListViewmodel extends _$GoalListViewmodel {
  late final GetAllGoalsUseCase _getAllGoals;
  late final BuildGoalTreeUseCase _buildGoalTree;

  @override
  GoalListState build() {
    _getAllGoals = ref.watch(getAllGoalsUseCaseProvider);
    _buildGoalTree = ref.watch(buildGoalTreeUseCaseProvider);

    _loadGoals();
    return const GoalListState.initial();
  }

  Future<void> loadGoals() => _loadGoals();

  Future<void> _loadGoals() async {
    state = const GoalListState.loading();
    final result = await _getAllGoals();
    await result.fold(
      (failure) async =>
          state = GoalListState.error(message: failure.toString()),
      (goals) async {
        final trees = <GoalTreeNode>[];
        for (final goal in goals) {
          trees.add(await _buildGoalTree(goal));
        }
        state = GoalListState.loaded(goals: trees);
      },
    );
  }
}

@Riverpod(dependencies: [buildGoalTreeUseCase])
class GoalDetailViewmodel extends _$GoalDetailViewmodel {
  late final BuildGoalTreeUseCase _buildGoalTree;

  @override
  GoalDetailState build(String goalId) {
    _buildGoalTree = ref.watch(buildGoalTreeUseCaseProvider);

    _loadGoal();
    return const GoalDetailState.initial();
  }

  Future<void> _loadGoal() async {
    state = const GoalDetailState.loading();
    final repo = getIt<TaskRepository>();
    final result = await repo.getTaskById(goalId);
    await result.fold(
      (failure) async =>
          state = GoalDetailState.error(message: failure.toString()),
      (task) async {
        final tree = await _buildGoalTree(task);
        state = GoalDetailState.loaded(goal: tree);
      },
    );
  }

  Future<void> refresh() => _loadGoal();
}

// -- Provider implementations that bridge GetIt → Riverpod --

@riverpod
GetAllGoalsUseCase getAllGoalsUseCase(Ref ref) =>
    GetAllGoalsUseCase(getIt<TaskRepository>());

@riverpod
BuildGoalTreeUseCase buildGoalTreeUseCase(Ref ref) =>
    BuildGoalTreeUseCase(getIt<TaskRepository>());
