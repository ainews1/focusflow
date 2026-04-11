import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:focusflow/features/task/domain/entities/task_entity.dart';

part 'task_state.freezed.dart';

@freezed
sealed class TaskListState with _$TaskListState {
  const factory TaskListState.initial() = TaskListInitial;
  const factory TaskListState.loading() = TaskListLoading;
  const factory TaskListState.loaded({
    required List<TaskEntity> tasks,
    TaskStatus? filter,
  }) = TaskListLoaded;
  const factory TaskListState.error({required String message}) = TaskListError;
}

@freezed
sealed class TaskDetailState with _$TaskDetailState {
  const factory TaskDetailState.initial() = TaskDetailInitial;
  const factory TaskDetailState.loading() = TaskDetailLoading;
  const factory TaskDetailState.loaded({required TaskEntity task}) =
      TaskDetailLoaded;
  const factory TaskDetailState.saving() = TaskDetailSaving;
  const factory TaskDetailState.error({required String message}) =
      TaskDetailError;
}
