import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:focusflow/features/goal_tree/domain/entities/goal_tree_node.dart';

part 'goal_tree_state.freezed.dart';

@freezed
sealed class GoalListState with _$GoalListState {
  const factory GoalListState.initial() = GoalListInitial;
  const factory GoalListState.loading() = GoalListLoading;
  const factory GoalListState.loaded({
    required List<GoalTreeNode> goals,
  }) = GoalListLoaded;
  const factory GoalListState.error({required String message}) = GoalListError;
}

@freezed
sealed class GoalDetailState with _$GoalDetailState {
  const factory GoalDetailState.initial() = GoalDetailInitial;
  const factory GoalDetailState.loading() = GoalDetailLoading;
  const factory GoalDetailState.loaded({
    required GoalTreeNode goal,
  }) = GoalDetailLoaded;
  const factory GoalDetailState.error({required String message}) =
      GoalDetailError;
}
