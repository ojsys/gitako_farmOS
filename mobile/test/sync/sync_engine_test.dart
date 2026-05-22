import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gitako_mobile/data/local/database.dart';
import 'package:gitako_mobile/data/sync/sync_api.dart';
import 'package:gitako_mobile/data/sync/sync_engine.dart';

/// Stub SyncApi that records pushes and returns canned responses.
class FakeSyncApi implements SyncApi {
  FakeSyncApi();

  final List<List<SyncOp>> pushedBatches = [];
  SyncPushResult Function(List<SyncOp> ops) onPush =
      (ops) => SyncPushResult(
            accepted: [for (final o in ops) SyncAccepted(rowId: o.rowId, serverSeq: 1)],
            conflicts: const [],
          );

  SyncPullResult Function(int since) onPull =
      (_) => SyncPullResult(changes: const [], nextSince: 0, hasMore: false);

  @override
  Future<SyncPushResult> push(List<SyncOp> ops) async {
    pushedBatches.add(ops);
    return onPush(ops);
  }

  @override
  Future<SyncPullResult> pull({required int since, int limit = 500}) async {
    return onPull(since);
  }
}

/// Connectivity stub that never emits (engine starts "online" via _online=true).
class StaticConnectivity implements Connectivity {
  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream<List<ConnectivityResult>>.empty();

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async =>
      [ConnectivityResult.wifi];
}

void main() {
  late AppDatabase db;
  late FakeSyncApi api;
  late SyncEngine engine;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    api = FakeSyncApi();
    engine = SyncEngine(db: db, api: api, connectivity: StaticConnectivity());
  });

  tearDown(() async {
    await engine.dispose();
    await db.close();
  });

  test('enqueued mutation gets pushed and removed from outbox', () async {
    await engine.enqueueMutation(
      table: 'sync_note',
      rowId: 'row-1',
      op: 'insert',
      payload: {'title': 'Hi'},
      clientSeq: 1,
    );
    expect(await db.outboxDao.count(), 1);

    await engine.requestSync();

    expect(api.pushedBatches.length, 1);
    expect(api.pushedBatches.first.first.rowId, 'row-1');
    expect(await db.outboxDao.count(), 0);
  });

  test('conflicts surface on the conflicts stream and stay in outbox', () async {
    api.onPush = (ops) => SyncPushResult(
          accepted: const [],
          conflicts: [
            SyncConflict(
              rowId: ops.first.rowId,
              serverPayload: const {'title': 'server'},
              clientPayload: const {'title': 'client'},
            )
          ],
        );

    final conflicts = <List<SyncConflict>>[];
    final sub = engine.conflictsStream.listen(conflicts.add);

    await engine.enqueueMutation(
      table: 'sync_note', rowId: 'row-x', op: 'update',
      payload: {'title': 'client'}, clientSeq: 2, baseUpdatedAt: '2000-01-01T00:00:00Z',
    );
    await engine.requestSync();
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(conflicts.length, 1);
    expect(conflicts.first.single.rowId, 'row-x');
    // Conflict row stays in outbox; attempts incremented.
    final pending = await db.outboxDao.pending();
    expect(pending.length, 1);
    expect(pending.single.attempts, 1);

    await sub.cancel();
  });

  test('pull applies inserts and advances the cursor', () async {
    engine.setTenant('tenant-1');
    api.onPull = (since) {
      if (since == 0) {
        return SyncPullResult(
          changes: [
            SyncChange(
              serverSeq: 5,
              table: 'sync_note',
              rowId: 'remote-1',
              op: 'insert',
              payload: {
                'tenant_id': 'tenant-1',
                'title': 'Server note',
                'body': 'from another device',
                'updated_at': '2026-05-22T10:00:00Z',
                'client_seq': 7,
              },
            ),
          ],
          nextSince: 5,
          hasMore: false,
        );
      }
      return SyncPullResult(changes: const [], nextSince: since, hasMore: false);
    };

    await engine.requestSync();

    final notes = await db.select(db.syncNotes).get();
    expect(notes.length, 1);
    expect(notes.single.id, 'remote-1');
    expect(notes.single.title, 'Server note');

    final cursor = await (db.select(db.syncCursors)
          ..where((t) => t.tenantId.equals('tenant-1')))
        .getSingle();
    expect(cursor.lastServerSeqAcked, 5);
  });

  test('pull applies deletes as tombstones', () async {
    engine.setTenant('tenant-1');
    // Seed a row.
    await db.into(db.syncNotes).insertOnConflictUpdate(SyncNotesCompanion.insert(
          id: 'doomed',
          tenantId: 'tenant-1',
          title: 'gone soon',
          updatedAt: '2026-05-22T09:00:00Z',
        ));

    api.onPull = (since) {
      if (since == 0) {
        return SyncPullResult(
          changes: [
            SyncChange(
              serverSeq: 1,
              table: 'sync_note',
              rowId: 'doomed',
              op: 'delete',
              payload: const {},
            ),
          ],
          nextSince: 1,
          hasMore: false,
        );
      }
      return SyncPullResult(changes: const [], nextSince: since, hasMore: false);
    };

    await engine.requestSync();

    final note = await (db.select(db.syncNotes)..where((t) => t.id.equals('doomed')))
        .getSingle();
    expect(note.deletedAt, isNotNull);
  });
}
