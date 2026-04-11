import 'package:focusflow/features/task/domain/entities/task_entity.dart';

sealed class TaskListIntent {
  const TaskListIntent();

  const factory TaskListIntent.load() = LoadTasksIntent;
  const factory TaskListIntent.refresh() = RefreshTasksIntent;
  const factory TaskListIntent.filter(TaskStatus? status) = FilterTasksIntent;
  const factory TaskListIntent.search(String query) = SearchTasksIntent;
  const factory TaskListIntent.delete(String id) = DeleteTaskIntent;
}

final class LoadTasksIntent extends TaskListIntent {
  const LoadTasksIntent();
}

final class RefreshTasksIntent extends TaskListIntent {
  const RefreshTasksIntent();
}

final class FilterTasksIntent extends TaskListIntent {
  const FilterTasksIntent(this.status);
  final TaskStatus? status;
}

final class SearchTasksIntent extends TaskListIntent {
  const SearchTasksIntent(this.query);
  final String query;
}

final class DeleteTaskIntent extends TaskListIntent {
  const DeleteTaskIntent(this.id);
  final String id;
}

sealed class TaskDetailIntent {
  const TaskDetailIntent();

  const factory TaskDetailIntent.load(String id) = LoadTaskDetailIntent;
  const factory TaskDetailIntent.save(TaskEntity task) = SaveTaskIntent;
  const factory TaskDetailIntent.toggleStatus() = ToggleStatusIntent;
  const factory TaskDetailIntent.addSubtask(String title) = AddSubtaskIntent;
}

final class LoadTaskDetailIntent extends TaskDetailIntent {
  const LoadTaskDetailIntent(this.id);
  final String id;
}

final class SaveTaskIntent extends TaskDetailIntent {
  const SaveTaskIntent(this.task);
  final TaskEntity task;
}

final class ToggleStatusIntent extends TaskDetailIntent {
  const ToggleStatusIntent();
}

final class AddSubtaskIntent extends TaskDetailIntent {
  const AddSubtaskIntent(this.title);
  final String title;
}
