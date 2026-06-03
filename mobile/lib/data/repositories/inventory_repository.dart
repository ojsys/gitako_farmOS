import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart' as uuid_pkg;

import '../local/database.dart';
import '../local/database_provider.dart';
import '../sync/sync_engine.dart';

/// Read + write operations against the local mirror of Store, InventoryItem,
/// and InventoryMovement. Every write goes through the outbox so changes
/// land server-side via the next sync.
class InventoryRepository {
  InventoryRepository(this._db, this._sync);
  final AppDatabase _db;
  final SyncEngine _sync;
  static const _uuid = uuid_pkg.Uuid();

  // ---------- Stores ----------

  Stream<List<Store>> watchStoresByFarm(String farmId) {
    return (_db.select(_db.stores)
          ..where((t) => t.farmId.equals(farmId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.name)]))
        .watch();
  }

  Future<String> createStore({
    required String tenantId,
    required String farmId,
    required String name,
    String locationNote = '',
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    await _db.transaction(() async {
      await _db.into(_db.stores).insert(StoresCompanion.insert(
            id: id,
            tenantId: tenantId,
            farmId: farmId,
            name: name,
            locationNote: Value(locationNote),
            updatedAt: now,
            clientSeq: const Value(1),
          ));
      await _sync.enqueueMutation(
        table: 'inventory_store',
        rowId: id,
        op: 'insert',
        payload: {
          'farm': farmId,
          'name': name,
          'location_note': locationNote,
        },
        clientSeq: 1,
      );
    });
    return id;
  }

  // ---------- Items ----------

  Stream<List<InventoryItem>> watchItemsByFarm(String farmId) {
    return (_db.select(_db.inventoryItems)
          ..where((t) => t.farmId.equals(farmId) & t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm(expression: t.category),
            (t) => OrderingTerm(expression: t.name),
          ]))
        .watch();
  }

  Future<String> createItem({
    required String tenantId,
    required String farmId,
    required String name,
    required String category,
    required String unit,
    double reorderLevel = 0,
    String sku = '',
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    await _db.transaction(() async {
      await _db.into(_db.inventoryItems).insert(InventoryItemsCompanion.insert(
            id: id,
            tenantId: tenantId,
            farmId: farmId,
            name: name,
            category: Value(category),
            unit: Value(unit),
            reorderLevel: Value(reorderLevel),
            sku: Value(sku),
            updatedAt: now,
            clientSeq: const Value(1),
          ));
      await _sync.enqueueMutation(
        table: 'inventory_inventoryitem',
        rowId: id,
        op: 'insert',
        payload: {
          'farm': farmId,
          'name': name,
          'category': category,
          'unit': unit,
          'reorder_level': reorderLevel,
          if (sku.isNotEmpty) 'sku': sku,
        },
        clientSeq: 1,
      );
    });
    return id;
  }

  // ---------- Movements ----------

  Stream<List<InventoryMovement>> watchRecentMovements(String tenantId, {int limit = 30}) {
    return (_db.select(_db.inventoryMovements)
          ..where((t) => t.tenantId.equals(tenantId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.occurredAt, mode: OrderingMode.desc)])
          ..limit(limit))
        .watch();
  }

  Future<String> recordMovement({
    required String tenantId,
    required String itemId,
    required String storeId,
    required String op,
    required double qty,
    int unitCostKobo = 0,
    String? refActivityId,
    String? transferPairId,
    String notes = '',
    DateTime? occurredAt,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    final occurredIso = (occurredAt ?? DateTime.now()).toUtc().toIso8601String();
    // Issues are stored as negative qty for raw sum-based stock math.
    final signedQty = (op == 'issue' && qty > 0) ? -qty : qty;
    await _db.transaction(() async {
      await _db.into(_db.inventoryMovements).insert(InventoryMovementsCompanion.insert(
            id: id,
            tenantId: tenantId,
            itemId: itemId,
            storeId: storeId,
            op: op,
            qty: signedQty,
            unitCostKobo: Value(unitCostKobo),
            refActivityId: Value(refActivityId),
            transferPairId: Value(transferPairId),
            notes: Value(notes),
            occurredAt: occurredIso,
            updatedAt: now,
            clientSeq: const Value(1),
          ));
      await _sync.enqueueMutation(
        table: 'inventory_inventorymovement',
        rowId: id,
        op: 'insert',
        payload: {
          'item': itemId,
          'store': storeId,
          'op': op,
          'qty': signedQty,
          'unit_cost_kobo': unitCostKobo,
          if (refActivityId != null) 'ref_activity': refActivityId,
          if (transferPairId != null) 'transfer_pair_id': transferPairId,
          if (notes.isNotEmpty) 'notes': notes,
          'occurred_at': occurredIso,
        },
        clientSeq: 1,
      );
    });
    return id;
  }
}

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  return InventoryRepository(ref.watch(databaseProvider), ref.watch(syncEngineProvider));
});

final storesByFarmProvider =
    StreamProvider.family<List<Store>, String>((ref, farmId) {
  return ref.watch(inventoryRepositoryProvider).watchStoresByFarm(farmId);
});

final itemsByFarmProvider =
    StreamProvider.family<List<InventoryItem>, String>((ref, farmId) {
  return ref.watch(inventoryRepositoryProvider).watchItemsByFarm(farmId);
});

final recentMovementsProvider =
    StreamProvider.family<List<InventoryMovement>, String>((ref, tenantId) {
  return ref.watch(inventoryRepositoryProvider).watchRecentMovements(tenantId);
});
