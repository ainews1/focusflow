import 'package:drift/drift.dart';
import 'package:focusflow/core/database/app_database.dart';

part 'chat_local_datasource.g.dart';

// ---------------------------------------------------------------------------
// Table definition
// ---------------------------------------------------------------------------

/// Stores chat messages for the AI agent conversation.
/// [role] is one of: 'user', 'assistant', 'system'.
class ChatMessagesTable extends Table {
  TextColumn get id => text()();
  TextColumn get role => text()();
  TextColumn get content => text()();
  TextColumn get functionCall => text().nullable()(); // JSON
  TextColumn get functionResult => text().nullable()(); // JSON
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// DAO
// ---------------------------------------------------------------------------

@DriftAccessor(tables: [ChatMessagesTable])
class ChatDao extends DatabaseAccessor<AppDatabase> with _$ChatDaoMixin {
  ChatDao(super.db);

  /// Insert a new chat message.
  Future<void> insertMessage(ChatMessagesTableCompanion message) {
    return into(chatMessagesTable).insert(message);
  }

  /// Insert a message, or replace the one with the same id.
  Future<void> upsertMessage(ChatMessagesTableCompanion message) async {
    // Update in place first so the row keeps its position in the conversation.
    final updated = await (update(chatMessagesTable)
          ..where((m) => m.id.equals(message.id.value)))
        .write(message);
    if (updated == 0) await insertMessage(message);
  }

  /// Get the most recent [limit] messages, ordered oldest-first so they can
  /// be displayed in a chat UI from top to bottom.
  Future<List<ChatMessagesTableData>> getRecentMessages({
    int limit = 50,
  }) async {
    final rows = await (select(chatMessagesTable)
          ..orderBy([
            (m) => OrderingTerm.desc(const CustomExpression<int>('rowid')),
          ])
          ..limit(limit))
        .get();
    return rows.reversed.toList();
  }

  /// Watch recent messages reactively.
  Stream<List<ChatMessagesTableData>> watchRecentMessages({
    int limit = 50,
  }) {
    return (select(chatMessagesTable)
          ..orderBy([
            (m) => OrderingTerm.desc(m.createdAt),
          ])
          ..limit(limit))
        .watch()
        .map((rows) => rows.reversed.toList());
  }

  /// Get messages filtered by [role].
  Future<List<ChatMessagesTableData>> getMessagesByRole(String role) {
    return (select(chatMessagesTable)
          ..where((m) => m.role.equals(role))
          ..orderBy([
            (m) => OrderingTerm.asc(m.createdAt),
          ]))
        .get();
  }

  /// Delete all chat messages (clear conversation history).
  Future<void> clearHistory() {
    return delete(chatMessagesTable).go();
  }

  /// Delete a single message by id.
  Future<void> deleteMessage(String id) {
    return (delete(chatMessagesTable)..where((m) => m.id.equals(id))).go();
  }

  /// Count total messages.
  Future<int> getMessageCount() async {
    final count = countAll();
    final query = selectOnly(chatMessagesTable)..addColumns([count]);
    final result = await query.map((row) => row.read(count)).getSingle();
    return result ?? 0;
  }
}
