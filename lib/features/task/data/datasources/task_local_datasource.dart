import 'package:drift/drift.dart';
import 'package:focusflow/core/database/app_database.dart';

part 'task_local_datasource.g.dart';

// ---------------------------------------------------------------------------
// Table definitions
// ---------------------------------------------------------------------------

/// Priority: 0=low, 1=medium, 2=high, 3=critical
/// Status:   0=todo, 1=inProgress, 2=done
class TasksTable extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  IntColumn get priority => integer().withDefault(const Constant(1))();
  IntColumn get status => integer().withDefault(const Constant(0))();
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get scheduledStart => dateTime().nullable()();
  DateTimeColumn get scheduledEnd => dateTime().nullable()();
  IntColumn get estimatedPomodoros =>
      integer().withDefault(const Constant(1))();
  IntColumn get completedPomodoros =>
      integer().withDefault(const Constant(0))();
  BoolColumn get isRecurring => boolean().withDefault(const Constant(false))();
  TextColumn get recurringRule => text().nullable()(); // JSON
  TextColumn get parentTaskId =>
      text().nullable().references(TasksTable, #id)();
  BoolColumn get isGoal => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class TagsTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().unique()();
  IntColumn get color => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class TaskTagsTable extends Table {
  TextColumn get taskId => text().references(TasksTable, #id)();
  TextColumn get tagId => text().references(TagsTable, #id)();

  @override
  Set<Column> get primaryKey => {taskId, tagId};
}

// ---------------------------------------------------------------------------
// DAO
// ---------------------------------------------------------------------------

@DriftAccessor(tables: [TasksTable, TagsTable, TaskTagsTable])
class TaskDao extends DatabaseAccessor<AppDatabase> with _$TaskDaoMixin {
  TaskDao(super.db);

  // ---- Basic CRUD ----------------------------------------------------------

  /// Standalone tasks, plus goal steps that are due or scheduled today.
  Expression<bool> _isListed($TasksTableTable t) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day + 1);
    Expression<bool> today(Expression<DateTime> column) =>
        column.isBiggerOrEqualValue(start) & column.isSmallerThanValue(end);
    return t.isGoal.equals(false) &
        (t.parentTaskId.isNull() | today(t.scheduledStart) | today(t.dueDate));
  }

  /// Every task with a calendar slot, including goal steps.
  Future<List<TasksTableData>> getScheduledTasks() {
    return (select(tasksTable)
          ..where(
            (t) => t.scheduledStart.isNotNull() & t.scheduledEnd.isNotNull(),
          ))
        .get();
  }

  /// Watch all tasks ordered by creation date (newest first).
  /// Goals are excluded; see [_isListed].
  Stream<List<TasksTableData>> watchAllTasks() {
    return (select(tasksTable)
          ..where(_isListed)
          ..orderBy([
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .watch();
  }

  /// Get all tasks as a one-shot future.
  /// Goals are excluded; see [_isListed].
  Future<List<TasksTableData>> getAllTasks() {
    return (select(tasksTable)
          ..where(_isListed)
          ..orderBy([
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .get();
  }

  /// Get a single task by its UUID.
  Future<TasksTableData?> getTaskById(String id) {
    return (select(tasksTable)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Watch a single task by its UUID.
  Stream<TasksTableData?> watchTaskById(String id) {
    return (select(tasksTable)..where((t) => t.id.equals(id)))
        .watchSingleOrNull();
  }

  /// Get tasks whose [dueDate] falls on the given [date] (same calendar day).
  Future<List<TasksTableData>> getTasksByDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (select(tasksTable)
          ..where((t) =>
              t.dueDate.isBiggerOrEqualValue(start) &
              t.dueDate.isSmallerThanValue(end)))
        .get();
  }

  /// Watch tasks that are scheduled (scheduledStart) on the given [date].
  Stream<List<TasksTableData>> watchTasksByDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (select(tasksTable)
          ..where((t) =>
              t.scheduledStart.isBiggerOrEqualValue(start) &
              t.scheduledStart.isSmallerThanValue(end))
          ..orderBy([
            (t) => OrderingTerm.asc(t.scheduledStart),
          ]))
        .watch();
  }

  /// Get tasks by status enum value (0=todo, 1=inProgress, 2=done).
  Future<List<TasksTableData>> getTasksByStatus(int status) {
    return (select(tasksTable)..where((t) => t.status.equals(status))).get();
  }

  /// Watch tasks by status.
  Stream<List<TasksTableData>> watchTasksByStatus(int status) {
    return (select(tasksTable)..where((t) => t.status.equals(status))).watch();
  }

  /// Insert a new task.
  Future<void> insertTask(TasksTableCompanion task) {
    return into(tasksTable).insert(task);
  }

  /// Update an existing task. Returns the number of affected rows.
  Future<int> updateTask(TasksTableCompanion task) {
    return (update(tasksTable)..where((t) => t.id.equals(task.id.value)))
        .write(task);
  }

  /// Delete a task by id. Also removes associated tag links and all children.
  Future<void> deleteTask(String id) async {
    // Recursively delete children first
    final children = await getChildTasks(id);
    for (final child in children) {
      await deleteTask(child.id);
    }
    await (delete(taskTagsTable)..where((tt) => tt.taskId.equals(id))).go();
    await (delete(tasksTable)..where((t) => t.id.equals(id))).go();
  }

  // ---- Tags ----------------------------------------------------------------

  /// Get all tags for a given task.
  Future<List<TagsTableData>> getTagsForTask(String taskId) {
    final query = select(tagsTable).join([
      innerJoin(
        taskTagsTable,
        taskTagsTable.tagId.equalsExp(tagsTable.id),
      ),
    ])
      ..where(taskTagsTable.taskId.equals(taskId));
    return query.map((row) => row.readTable(tagsTable)).get();
  }

  /// Get tasks together with their tags. Returns a map of task -> tags.
  Future<Map<TasksTableData, List<TagsTableData>>> getTasksWithTags() async {
    final tasks = await getAllTasks();
    final Map<TasksTableData, List<TagsTableData>> result = {};
    for (final task in tasks) {
      result[task] = await getTagsForTask(task.id);
    }
    return result;
  }

  /// Watch tasks together with their tags as a reactive stream.
  Stream<Map<TasksTableData, List<TagsTableData>>> watchTasksWithTags() {
    return watchAllTasks().asyncMap((tasks) async {
      final Map<TasksTableData, List<TagsTableData>> result = {};
      for (final task in tasks) {
        result[task] = await getTagsForTask(task.id);
      }
      return result;
    });
  }

  /// Add a tag link to a task.
  Future<void> addTagToTask(String taskId, String tagId) {
    return into(taskTagsTable).insert(
      TaskTagsTableCompanion.insert(taskId: taskId, tagId: tagId),
    );
  }

  /// Remove a tag link from a task.
  Future<void> removeTagFromTask(String taskId, String tagId) {
    return (delete(taskTagsTable)
          ..where((tt) => tt.taskId.equals(taskId) & tt.tagId.equals(tagId)))
        .go();
  }

  /// Insert a tag.
  Future<void> insertTag(TagsTableCompanion tag) {
    return into(tagsTable).insert(tag);
  }

  /// Get all tags.
  Future<List<TagsTableData>> getAllTags() => select(tagsTable).get();

  /// Delete a tag and all its task links.
  Future<void> deleteTag(String id) async {
    await (delete(taskTagsTable)..where((tt) => tt.tagId.equals(id))).go();
    await (delete(tagsTable)..where((t) => t.id.equals(id))).go();
  }

  // ---- Goals & Hierarchy ---------------------------------------------------

  /// Get all root goals (isGoal=true, no parent).
  Future<List<TasksTableData>> getAllGoals() {
    return (select(tasksTable)
          ..where((t) => t.isGoal.equals(true) & t.parentTaskId.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  /// Watch all root goals reactively.
  Stream<List<TasksTableData>> watchAllGoals() {
    return (select(tasksTable)
          ..where((t) => t.isGoal.equals(true) & t.parentTaskId.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// Get direct children of a task/goal.
  Future<List<TasksTableData>> getChildTasks(String parentId) {
    return (select(tasksTable)
          ..where((t) => t.parentTaskId.equals(parentId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  /// Watch direct children of a task/goal reactively.
  Stream<List<TasksTableData>> watchChildTasks(String parentId) {
    return (select(tasksTable)
          ..where((t) => t.parentTaskId.equals(parentId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  // ---- Search --------------------------------------------------------------

  /// Search tasks by title or description containing [query].
  Future<List<TasksTableData>> searchTasks(String query) {
    final pattern = '%$query%';
    return (select(tasksTable)
          ..where((t) => t.title.like(pattern) | t.description.like(pattern))
          ..orderBy([
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .get();
  }

  /// Reactive search.
  Stream<List<TasksTableData>> watchSearchTasks(String query) {
    final pattern = '%$query%';
    return (select(tasksTable)
          ..where((t) => t.title.like(pattern) | t.description.like(pattern))
          ..orderBy([
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .watch();
  }
}
