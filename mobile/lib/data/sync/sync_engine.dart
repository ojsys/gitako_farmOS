import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local/database.dart';
import '../local/database_provider.dart';
import 'outbox_dao.dart';
import 'sync_api.dart';

/// Sync engine — the heart of offline-first.
///
/// Responsibilities:
/// 1. **Push** — drain the local outbox to `POST /api/sync/push`, removing
///    accepted ops, surfacing conflicts in [conflictsStream] for the UI.
/// 2. **Pull** — read the per-tenant cursor, call `GET /api/sync/pull?since=N`,
///    apply each change to the local Drift tables, advance the cursor.
/// 3. **Trigger** — flush whenever connectivity returns, and on a manual
///    [requestSync] from the UI.
///
/// What this engine is NOT:
/// - It does not own UI. It exposes streams; widgets render them.
/// - It does not assume the JWT — that's set by the Dio interceptor.
/// - It does not handle background OS-level sync — Workmanager wiring lands
///   when we ship to play store; for now, foreground + connectivity is enough.
enum SyncStatus { idle, syncing, offline, error }

class SyncEngine {
  SyncEngine({
    required this.db,
    required this.api,
    required this.connectivity,
  }) {
    _connSub = connectivity.onConnectivityChanged.listen(_onConnectivity);
  }

  final AppDatabase db;
  final SyncApi api;
  final Connectivity connectivity;

  late final OutboxDao _outbox = db.outboxDao;

  final _status = StreamController<SyncStatus>.broadcast();
  final _conflicts = StreamController<List<SyncConflict>>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _connSub;
  bool _online = true;
  bool _busy = false;
  String? _activeTenantId;

  Stream<SyncStatus> get statusStream => _status.stream;
  Stream<List<SyncConflict>> get conflictsStream => _conflicts.stream;
  Stream<int> get pendingCountStream => _outbox.watchCount();

  void setTenant(String? tenantId) {
    _activeTenantId = tenantId;
  }

  Future<void> _onConnectivity(List<ConnectivityResult> results) async {
    final wasOnline = _online;
    _online = results.any((r) => r != ConnectivityResult.none);
    if (_online && !wasOnline) {
      await requestSync();
    } else if (!_online) {
      _status.add(SyncStatus.offline);
    }
  }

  /// Enqueue a local mutation. Writes the row + outbox entry in one transaction.
  ///
  /// Domain repositories call this rather than touching the outbox directly.
  Future<void> enqueueMutation({
    required String table,
    required String rowId,
    required String op,
    required Map<String, dynamic> payload,
    required int clientSeq,
    String? baseUpdatedAt,
  }) async {
    await _outbox.enqueue(
      table: table,
      rowId: rowId,
      op: op,
      payload: payload,
      clientSeq: clientSeq,
      baseUpdatedAt: baseUpdatedAt,
    );
  }

  Future<void> requestSync() async {
    if (_busy) return;
    if (!_online) {
      _status.add(SyncStatus.offline);
      return;
    }
    _busy = true;
    _status.add(SyncStatus.syncing);
    try {
      await _flushOutbox();
      await _pull();
      _status.add(SyncStatus.idle);
    } on DioException catch (e) {
      _status.add(_isNetwork(e) ? SyncStatus.offline : SyncStatus.error);
    } catch (_) {
      _status.add(SyncStatus.error);
    } finally {
      _busy = false;
    }
  }

  Future<void> _flushOutbox() async {
    while (true) {
      final batch = await _outbox.pending(limit: 50);
      if (batch.isEmpty) return;
      final ops = batch.map((e) => SyncOp(
            table: e.targetTable,
            rowId: e.rowId,
            op: e.op,
            payload: (jsonDecode(e.payloadJson) as Map).cast<String, dynamic>(),
            clientSeq: e.clientSeq,
            baseUpdatedAt: e.baseUpdatedAt,
          )).toList();

      final result = await api.push(ops);

      final acceptedIds = result.accepted.map((a) => a.rowId).toSet();
      for (final entry in batch) {
        if (acceptedIds.contains(entry.rowId)) {
          await _outbox.deleteById(entry.id);
        } else {
          await _outbox.incrementAttempts(entry.id);
        }
      }

      if (result.conflicts.isNotEmpty) {
        _conflicts.add(result.conflicts);
      }

      // If nothing was accepted in this batch, stop to avoid infinite loop.
      if (result.accepted.isEmpty) return;
    }
  }

  Future<void> _pull() async {
    final tenantId = _activeTenantId;
    if (tenantId == null) return;

    final cursorRow = await (db.select(db.syncCursors)
          ..where((t) => t.tenantId.equals(tenantId)))
        .getSingleOrNull();
    int since = cursorRow?.lastServerSeqAcked ?? 0;

    while (true) {
      final result = await api.pull(since: since, limit: 500);
      if (result.changes.isEmpty) {
        await _writeCursor(tenantId, result.nextSince);
        return;
      }

      await db.transaction(() async {
        for (final change in result.changes) {
          await _applyChange(change);
        }
      });

      since = result.nextSince;
      await _writeCursor(tenantId, since);
      if (!result.hasMore) return;
    }
  }

  Future<void> _writeCursor(String tenantId, int seq) {
    return db.into(db.syncCursors).insertOnConflictUpdate(
          SyncCursorsCompanion.insert(
            tenantId: tenantId,
            lastServerSeqAcked: Value(seq),
            lastPullAt: Value(DateTime.now()),
          ),
        );
  }

  Future<void> _applyChange(SyncChange change) async {
    switch (change.table) {
      case 'sync_note':
        await _applyNoteChange(change);
      case 'sync_tag':
        await _applyTagChange(change);
      default:
        // Unknown table — newer server schema than client. Skip safely.
        return;
    }
  }

  Future<void> _applyNoteChange(SyncChange change) async {
    if (change.op == 'delete') {
      await (db.update(db.syncNotes)..where((t) => t.id.equals(change.rowId)))
          .write(SyncNotesCompanion(deletedAt: Value(DateTime.now().toIso8601String())));
      return;
    }
    final p = change.payload;
    await db.into(db.syncNotes).insertOnConflictUpdate(SyncNotesCompanion.insert(
          id: change.rowId,
          tenantId: p['tenant_id'] as String,
          title: p['title'] as String? ?? '',
          body: Value(p['body'] as String? ?? ''),
          updatedAt: p['updated_at'] as String? ?? DateTime.now().toIso8601String(),
          deletedAt: Value(p['deleted_at'] as String?),
          clientSeq: Value((p['client_seq'] as num?)?.toInt() ?? 0),
        ));
  }

  Future<void> _applyTagChange(SyncChange change) async {
    if (change.op == 'delete') {
      await (db.update(db.syncTags)..where((t) => t.id.equals(change.rowId)))
          .write(SyncTagsCompanion(deletedAt: Value(DateTime.now().toIso8601String())));
      return;
    }
    final p = change.payload;
    await db.into(db.syncTags).insertOnConflictUpdate(SyncTagsCompanion.insert(
          id: change.rowId,
          tenantId: p['tenant_id'] as String,
          name: p['name'] as String? ?? '',
          color: Value(p['color'] as String? ?? 'green'),
          updatedAt: p['updated_at'] as String? ?? DateTime.now().toIso8601String(),
          deletedAt: Value(p['deleted_at'] as String?),
          clientSeq: Value((p['client_seq'] as num?)?.toInt() ?? 0),
        ));
  }

  bool _isNetwork(DioException e) =>
      e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.sendTimeout;

  Future<void> dispose() async {
    await _connSub?.cancel();
    await _status.close();
    await _conflicts.close();
  }
}

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final engine = SyncEngine(
    db: ref.watch(databaseProvider),
    api: ref.watch(syncApiProvider),
    connectivity: Connectivity(),
  );
  ref.onDispose(engine.dispose);
  return engine;
});

final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  return ref.watch(syncEngineProvider).statusStream;
});

final syncPendingCountProvider = StreamProvider<int>((ref) {
  return ref.watch(syncEngineProvider).pendingCountStream;
});

final syncConflictsProvider = StreamProvider<List<SyncConflict>>((ref) {
  return ref.watch(syncEngineProvider).conflictsStream;
});
