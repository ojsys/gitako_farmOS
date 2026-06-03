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
      case 'farms_farm':
        await _applyFarmChange(change);
      case 'farms_staffmembership':
        await _applyMembershipChange(change);
      case 'enterprises_enterprise':
        await _applyEnterpriseChange(change);
      case 'activities_activity':
        await _applyActivityChange(change);
      case 'inventory_store':
        await _applyStoreChange(change);
      case 'inventory_inventoryitem':
        await _applyItemChange(change);
      case 'inventory_inventorymovement':
        await _applyMovementChange(change);
      case 'finance_account':
        await _applyAccountChange(change);
      case 'finance_transaction':
        await _applyTransactionChange(change);
      default:
        // Unknown table — newer server schema than client. Skip safely.
        return;
    }
  }

  Future<void> _applyAccountChange(SyncChange change) async {
    if (change.op == 'delete') {
      await (db.update(db.accounts)..where((t) => t.id.equals(change.rowId)))
          .write(AccountsCompanion(deletedAt: Value(DateTime.now().toIso8601String())));
      return;
    }
    final p = change.payload;
    await db.into(db.accounts).insertOnConflictUpdate(AccountsCompanion.insert(
          id: change.rowId,
          tenantId: p['tenant_id'] as String? ?? '',
          farmId: p['farm'] as String? ?? p['farm_id'] as String? ?? '',
          type: Value(p['type'] as String? ?? 'cash'),
          name: p['name'] as String? ?? '',
          openingBalanceKobo: Value((p['opening_balance_kobo'] as num?)?.toInt() ?? 0),
          currency: Value(p['currency'] as String? ?? 'NGN'),
          balanceKobo: Value((p['balance_kobo'] as num?)?.toInt() ?? 0),
          updatedAt: p['updated_at'] as String? ?? DateTime.now().toIso8601String(),
          deletedAt: Value(p['deleted_at'] as String?),
          clientSeq: Value((p['client_seq'] as num?)?.toInt() ?? 0),
        ));
  }

  Future<void> _applyTransactionChange(SyncChange change) async {
    if (change.op == 'delete') {
      await (db.update(db.transactions)..where((t) => t.id.equals(change.rowId)))
          .write(TransactionsCompanion(deletedAt: Value(DateTime.now().toIso8601String())));
      return;
    }
    final p = change.payload;
    await db.into(db.transactions).insertOnConflictUpdate(TransactionsCompanion.insert(
          id: change.rowId,
          tenantId: p['tenant_id'] as String? ?? '',
          farmId: p['farm'] as String? ?? p['farm_id'] as String? ?? '',
          accountId: p['account'] as String? ?? p['account_id'] as String? ?? '',
          kind: p['kind'] as String? ?? 'expense',
          amountKobo: (p['amount_kobo'] as num?)?.toInt() ?? 0,
          partyId: Value(p['party'] as String? ?? p['party_id'] as String?),
          enterpriseId: Value(p['enterprise'] as String? ?? p['enterprise_id'] as String?),
          enterpriseName: Value(p['enterprise_name'] as String? ?? ''),
          activityId: Value(p['activity'] as String? ?? p['activity_id'] as String?),
          refInventoryMovementId: Value(p['ref_inventory_movement'] as String?
              ?? p['ref_inventory_movement_id'] as String?),
          receiptKey: Value(p['receipt_key'] as String? ?? ''),
          postedAt: p['posted_at'] as String? ?? DateTime.now().toIso8601String(),
          reversalOfId: Value(p['reversal_of'] as String? ?? p['reversal_of_id'] as String?),
          transferPairId: Value(p['transfer_pair_id'] as String?),
          description: Value(p['description'] as String? ?? ''),
          updatedAt: p['updated_at'] as String? ?? DateTime.now().toIso8601String(),
          deletedAt: Value(p['deleted_at'] as String?),
          clientSeq: Value((p['client_seq'] as num?)?.toInt() ?? 0),
        ));
  }

  Future<void> _applyStoreChange(SyncChange change) async {
    if (change.op == 'delete') {
      await (db.update(db.stores)..where((t) => t.id.equals(change.rowId)))
          .write(StoresCompanion(deletedAt: Value(DateTime.now().toIso8601String())));
      return;
    }
    final p = change.payload;
    await db.into(db.stores).insertOnConflictUpdate(StoresCompanion.insert(
          id: change.rowId,
          tenantId: p['tenant_id'] as String? ?? '',
          farmId: p['farm'] as String? ?? p['farm_id'] as String? ?? '',
          name: p['name'] as String? ?? '',
          locationNote: Value(p['location_note'] as String? ?? ''),
          updatedAt: p['updated_at'] as String? ?? DateTime.now().toIso8601String(),
          deletedAt: Value(p['deleted_at'] as String?),
          clientSeq: Value((p['client_seq'] as num?)?.toInt() ?? 0),
        ));
  }

  Future<void> _applyItemChange(SyncChange change) async {
    if (change.op == 'delete') {
      await (db.update(db.inventoryItems)..where((t) => t.id.equals(change.rowId)))
          .write(InventoryItemsCompanion(deletedAt: Value(DateTime.now().toIso8601String())));
      return;
    }
    final p = change.payload;
    await db.into(db.inventoryItems).insertOnConflictUpdate(InventoryItemsCompanion.insert(
          id: change.rowId,
          tenantId: p['tenant_id'] as String? ?? '',
          farmId: p['farm'] as String? ?? p['farm_id'] as String? ?? '',
          name: p['name'] as String? ?? '',
          category: Value(p['category'] as String? ?? 'other'),
          unit: Value(p['unit'] as String? ?? 'unit'),
          valuationMethod: Value(p['valuation_method'] as String? ?? 'weighted_avg'),
          reorderLevel: Value(_toReal(p['reorder_level'])),
          sku: Value(p['sku'] as String? ?? ''),
          onHand: Value(_toReal(p['on_hand'])),
          valueKobo: Value((p['value_kobo'] as num?)?.toInt() ?? 0),
          updatedAt: p['updated_at'] as String? ?? DateTime.now().toIso8601String(),
          deletedAt: Value(p['deleted_at'] as String?),
          clientSeq: Value((p['client_seq'] as num?)?.toInt() ?? 0),
        ));
  }

  Future<void> _applyMovementChange(SyncChange change) async {
    if (change.op == 'delete') {
      await (db.update(db.inventoryMovements)..where((t) => t.id.equals(change.rowId)))
          .write(InventoryMovementsCompanion(deletedAt: Value(DateTime.now().toIso8601String())));
      return;
    }
    final p = change.payload;
    await db.into(db.inventoryMovements).insertOnConflictUpdate(InventoryMovementsCompanion.insert(
          id: change.rowId,
          tenantId: p['tenant_id'] as String? ?? '',
          itemId: p['item'] as String? ?? p['item_id'] as String? ?? '',
          storeId: p['store'] as String? ?? p['store_id'] as String? ?? '',
          op: p['op'] as String? ?? '',
          qty: _toReal(p['qty']),
          unitCostKobo: Value((p['unit_cost_kobo'] as num?)?.toInt() ?? 0),
          refActivityId: Value(p['ref_activity'] as String? ?? p['ref_activity_id'] as String?),
          transferPairId: Value(p['transfer_pair_id'] as String?),
          notes: Value(p['notes'] as String? ?? ''),
          occurredAt: p['occurred_at'] as String? ?? DateTime.now().toIso8601String(),
          updatedAt: p['updated_at'] as String? ?? DateTime.now().toIso8601String(),
          deletedAt: Value(p['deleted_at'] as String?),
          clientSeq: Value((p['client_seq'] as num?)?.toInt() ?? 0),
        ));
  }

  double _toReal(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  Future<void> _applyFarmChange(SyncChange change) async {
    if (change.op == 'delete') {
      await (db.update(db.farms)..where((t) => t.id.equals(change.rowId)))
          .write(FarmsCompanion(deletedAt: Value(DateTime.now().toIso8601String())));
      return;
    }
    final p = change.payload;
    final loc = p['location'];
    double? lat, lng;
    if (loc is Map) {
      lat = (loc['lat'] as num?)?.toDouble();
      lng = (loc['lng'] as num?)?.toDouble();
    }
    await db.into(db.farms).insertOnConflictUpdate(FarmsCompanion.insert(
          id: change.rowId,
          name: p['name'] as String? ?? '',
          ownerUserId: p['owner'] as String? ?? p['owner_id'] as String? ?? '',
          locationLat: Value(lat),
          locationLng: Value(lng),
          boundaryGeojson: Value(p['boundary'] is Map ? p['boundary'].toString() : null),
          addressText: Value(p['address_text'] as String? ?? ''),
          region: Value(p['region'] as String? ?? ''),
          updatedAt: p['updated_at'] as String? ?? DateTime.now().toIso8601String(),
          deletedAt: Value(p['deleted_at'] as String?),
          clientSeq: Value((p['client_seq'] as num?)?.toInt() ?? 0),
        ));
  }

  Future<void> _applyMembershipChange(SyncChange change) async {
    if (change.op == 'delete') {
      await (db.update(db.staffMemberships)..where((t) => t.id.equals(change.rowId)))
          .write(StaffMembershipsCompanion(deletedAt: Value(DateTime.now().toIso8601String())));
      return;
    }
    final p = change.payload;
    await db.into(db.staffMemberships).insertOnConflictUpdate(StaffMembershipsCompanion.insert(
          id: change.rowId,
          userId: p['user'] as String? ?? p['user_id'] as String? ?? '',
          farmId: p['farm'] as String? ?? p['farm_id'] as String? ?? '',
          role: p['role'] as String? ?? 'viewer',
          userPhone: Value(p['user_phone'] as String? ?? ''),
          userName: Value(p['user_name'] as String? ?? ''),
          invitedAt: p['invited_at'] as String? ?? DateTime.now().toIso8601String(),
          acceptedAt: Value(p['accepted_at'] as String?),
          updatedAt: p['updated_at'] as String? ?? DateTime.now().toIso8601String(),
          deletedAt: Value(p['deleted_at'] as String?),
          clientSeq: Value((p['client_seq'] as num?)?.toInt() ?? 0),
        ));
  }

  Future<void> _applyEnterpriseChange(SyncChange change) async {
    if (change.op == 'delete') {
      await (db.update(db.enterprises)..where((t) => t.id.equals(change.rowId)))
          .write(EnterprisesCompanion(deletedAt: Value(DateTime.now().toIso8601String())));
      return;
    }
    final p = change.payload;
    final attrs = p['attrs'];
    await db.into(db.enterprises).insertOnConflictUpdate(EnterprisesCompanion.insert(
          id: change.rowId,
          tenantId: p['tenant_id'] as String? ?? '',
          farmId: p['farm'] as String? ?? p['farm_id'] as String? ?? '',
          type: p['type'] as String? ?? '',
          name: p['name'] as String? ?? '',
          lifecycleState: Value(p['lifecycle_state'] as String? ?? 'planned'),
          startDate: Value(p['start_date'] as String?),
          endDate: Value(p['end_date'] as String?),
          attrsJson: Value(attrs is Map ? jsonEncode(attrs) : '{}'),
          updatedAt: p['updated_at'] as String? ?? DateTime.now().toIso8601String(),
          deletedAt: Value(p['deleted_at'] as String?),
          clientSeq: Value((p['client_seq'] as num?)?.toInt() ?? 0),
        ));
  }

  Future<void> _applyActivityChange(SyncChange change) async {
    if (change.op == 'delete') {
      await (db.update(db.activities)..where((t) => t.id.equals(change.rowId)))
          .write(ActivitiesCompanion(deletedAt: Value(DateTime.now().toIso8601String())));
      return;
    }
    final p = change.payload;
    final gps = p['gps_point'];
    double? lat, lng;
    if (gps is Map) {
      lat = (gps['lat'] as num?)?.toDouble();
      lng = (gps['lng'] as num?)?.toDouble();
    }
    final photoKeys = p['photo_keys'];
    final attrs = p['attrs'];
    await db.into(db.activities).insertOnConflictUpdate(ActivitiesCompanion.insert(
          id: change.rowId,
          tenantId: p['tenant_id'] as String? ?? '',
          enterpriseId: p['enterprise'] as String? ?? p['enterprise_id'] as String? ?? '',
          type: p['type'] as String? ?? '',
          actorUserId: Value(p['actor_user'] as String? ?? p['actor_user_id'] as String?),
          performedByUserId: Value(p['performed_by'] as String? ?? p['performed_by_id'] as String?),
          performedByLabel: Value(p['performed_by_label'] as String? ?? ''),
          occurredAt: p['occurred_at'] as String? ?? DateTime.now().toIso8601String(),
          weather: Value(p['weather'] as String? ?? ''),
          gpsLat: Value(lat),
          gpsLng: Value(lng),
          photoKeysJson: Value(photoKeys is List ? jsonEncode(photoKeys) : '[]'),
          costKobo: Value((p['cost_kobo'] as num?)?.toInt() ?? 0),
          notes: Value(p['notes'] as String? ?? ''),
          attrsJson: Value(attrs is Map ? jsonEncode(attrs) : '{}'),
          approvedAt: Value(p['approved_at'] as String?),
          approvedBy: Value(p['approved_by'] as String?),
          updatedAt: p['updated_at'] as String? ?? DateTime.now().toIso8601String(),
          deletedAt: Value(p['deleted_at'] as String?),
          clientSeq: Value((p['client_seq'] as num?)?.toInt() ?? 0),
        ));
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
