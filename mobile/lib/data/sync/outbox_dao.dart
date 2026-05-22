import 'dart:convert';

import 'package:drift/drift.dart';

import '../local/database.dart';

part 'outbox_dao.g.dart';

/// Local outbox queue.
///
/// Every domain repository writes its mutation to (a) the local table and
/// (b) this outbox in the same Drift transaction. The sync engine drains
/// the outbox in FIFO order; on success the row is deleted, on conflict
/// the row stays and is surfaced via [pendingConflicts] for the UI.
@DriftAccessor(tables: [OutboxEntries])
class OutboxDao extends DatabaseAccessor<AppDatabase> with _$OutboxDaoMixin {
  OutboxDao(super.db);

  Future<int> enqueue({
    required String table,
    required String rowId,
    required String op,
    required Map<String, dynamic> payload,
    required int clientSeq,
    String? baseUpdatedAt,
  }) {
    return into(outboxEntries).insert(OutboxEntriesCompanion.insert(
      targetTable: table,
      rowId: rowId,
      op: op,
      payloadJson: jsonEncode(payload),
      clientSeq: clientSeq,
      baseUpdatedAt: Value(baseUpdatedAt),
    ));
  }

  Future<List<OutboxEntry>> pending({int limit = 100}) {
    return (select(outboxEntries)
          ..orderBy([(t) => OrderingTerm(expression: t.id)])
          ..limit(limit))
        .get();
  }

  Future<void> deleteById(int id) {
    return (delete(outboxEntries)..where((t) => t.id.equals(id))).go();
  }

  Future<void> markFailed(int id, String error) {
    return (update(outboxEntries)..where((t) => t.id.equals(id))).write(
      OutboxEntriesCompanion(
        attempts: const Value.absent(),
        lastError: Value(error),
      ),
    );
  }

  Future<void> incrementAttempts(int id) {
    return customUpdate(
      'UPDATE outbox_entries SET attempts = attempts + 1 WHERE id = ?',
      variables: [Variable.withInt(id)],
      updates: {outboxEntries},
    );
  }

  Future<int> count() async {
    final row = await customSelect(
      'SELECT COUNT(*) AS c FROM outbox_entries',
      readsFrom: {outboxEntries},
    ).getSingle();
    return row.read<int>('c');
  }

  Stream<int> watchCount() {
    return customSelect(
      'SELECT COUNT(*) AS c FROM outbox_entries',
      readsFrom: {outboxEntries},
    ).watchSingle().map((row) => row.read<int>('c'));
  }
}
