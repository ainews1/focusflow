import 'package:drift/drift.dart';
import 'package:focusflow/core/database/app_database.dart';

part 'pomodoro_local_datasource.g.dart';

// ---------------------------------------------------------------------------
// Table definition
// ---------------------------------------------------------------------------

/// Type: 0=work, 1=shortBreak, 2=longBreak
class PomodoroSessionsTable extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text().nullable()();
  IntColumn get type => integer().withDefault(const Constant(0))();
  IntColumn get duration => integer()(); // in seconds
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  BoolColumn get wasCompleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// DAO
// ---------------------------------------------------------------------------

@DriftAccessor(tables: [PomodoroSessionsTable])
class PomodoroDao extends DatabaseAccessor<AppDatabase>
    with _$PomodoroDaoMixin {
  PomodoroDao(super.db);

  /// Insert a new pomodoro session.
  Future<void> insertSession(PomodoroSessionsTableCompanion session) {
    return into(pomodoroSessionsTable).insert(session);
  }

  /// Update an existing session (e.g. mark completed).
  Future<int> updateSession(PomodoroSessionsTableCompanion session) {
    return (update(pomodoroSessionsTable)
          ..where((s) => s.id.equals(session.id.value)))
        .write(session);
  }

  /// Get sessions whose [startedAt] falls on the given calendar [date].
  Future<List<PomodoroSessionsTableData>> getSessionsByDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (select(pomodoroSessionsTable)
          ..where((s) =>
              s.startedAt.isBiggerOrEqualValue(start) &
              s.startedAt.isSmallerThanValue(end))
          ..orderBy([
            (s) => OrderingTerm.desc(s.startedAt),
          ]))
        .get();
  }

  /// Watch sessions for a given date reactively.
  Stream<List<PomodoroSessionsTableData>> watchSessionsByDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (select(pomodoroSessionsTable)
          ..where((s) =>
              s.startedAt.isBiggerOrEqualValue(start) &
              s.startedAt.isSmallerThanValue(end))
          ..orderBy([
            (s) => OrderingTerm.desc(s.startedAt),
          ]))
        .watch();
  }

  /// Get all completed sessions linked to a specific task.
  Future<List<PomodoroSessionsTableData>> getSessionsByTask(String taskId) {
    return (select(pomodoroSessionsTable)
          ..where((s) => s.taskId.equals(taskId))
          ..orderBy([
            (s) => OrderingTerm.desc(s.startedAt),
          ]))
        .get();
  }

  /// Watch sessions for a specific task.
  Stream<List<PomodoroSessionsTableData>> watchSessionsByTask(String taskId) {
    return (select(pomodoroSessionsTable)
          ..where((s) => s.taskId.equals(taskId))
          ..orderBy([
            (s) => OrderingTerm.desc(s.startedAt),
          ]))
        .watch();
  }

  /// Calculate the number of consecutive days (ending today or yesterday) that
  /// have at least one completed work session. Returns the streak count.
  Future<int> getStreakDays() async {
    final now = DateTime.now();
    var currentDay = DateTime(now.year, now.month, now.day);
    int streak = 0;

    while (true) {
      final nextDay = currentDay.add(const Duration(days: 1));
      final sessions = await (select(pomodoroSessionsTable)
            ..where((s) =>
                s.startedAt.isBiggerOrEqualValue(currentDay) &
                s.startedAt.isSmallerThanValue(nextDay) &
                s.wasCompleted.equals(true) &
                s.type.equals(0))) // work sessions only
          .get();

      if (sessions.isEmpty) {
        // Allow today to be empty — check if yesterday had sessions
        if (streak == 0 &&
            currentDay == DateTime(now.year, now.month, now.day)) {
          currentDay = currentDay.subtract(const Duration(days: 1));
          continue;
        }
        break;
      }

      streak++;
      currentDay = currentDay.subtract(const Duration(days: 1));
    }

    return streak;
  }

  /// Get the total focus time in seconds for completed work sessions,
  /// optionally filtered by a date range.
  Future<int> getTotalFocusTime({DateTime? from, DateTime? to}) async {
    var query = select(pomodoroSessionsTable)
      ..where(
          (s) => s.wasCompleted.equals(true) & s.type.equals(0)); // work only

    if (from != null) {
      query = query..where((s) => s.startedAt.isBiggerOrEqualValue(from));
    }
    if (to != null) {
      query = query..where((s) => s.startedAt.isSmallerThanValue(to));
    }

    final sessions = await query.get();
    return sessions.fold<int>(0, (sum, s) => sum + s.duration);
  }

  /// Get session history with optional limit and offset for pagination.
  Future<List<PomodoroSessionsTableData>> getSessionHistory({
    int limit = 50,
    int offset = 0,
  }) {
    return (select(pomodoroSessionsTable)
          ..orderBy([
            (s) => OrderingTerm.desc(s.startedAt),
          ])
          ..limit(limit, offset: offset))
        .get();
  }

  /// Watch full session history reactively.
  Stream<List<PomodoroSessionsTableData>> watchSessionHistory({
    int limit = 50,
  }) {
    return (select(pomodoroSessionsTable)
          ..orderBy([
            (s) => OrderingTerm.desc(s.startedAt),
          ])
          ..limit(limit))
        .watch();
  }

  /// Delete a session by id.
  Future<void> deleteSession(String id) {
    return (delete(pomodoroSessionsTable)..where((s) => s.id.equals(id))).go();
  }
}
