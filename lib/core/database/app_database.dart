import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:focusflow/features/task/data/datasources/task_local_datasource.dart';
import 'package:focusflow/features/pomodoro/data/datasources/pomodoro_local_datasource.dart';
import 'package:focusflow/features/agent_chat/data/datasources/chat_local_datasource.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    TasksTable,
    TagsTable,
    TaskTagsTable,
    PomodoroSessionsTable,
    ChatMessagesTable,
  ],
  daos: [
    TaskDao,
    PomodoroDao,
    ChatDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor that accepts a custom [QueryExecutor], useful for testing.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.addColumn(tasksTable, tasksTable.isGoal);
        }
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'focusflow.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
