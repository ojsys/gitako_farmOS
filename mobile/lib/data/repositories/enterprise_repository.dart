import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart' as uuid_pkg;

import '../local/database.dart';
import '../local/database_provider.dart';
import '../sync/sync_engine.dart';

class EnterpriseRepository {
  EnterpriseRepository(this._db, this._sync);
  final AppDatabase _db;
  final SyncEngine _sync;
  static const _uuid = uuid_pkg.Uuid();

  Stream<List<Enterprise>> watchByFarm(String farmId) {
    return (_db.select(_db.enterprises)
          ..where((t) => t.farmId.equals(farmId) & t.deletedAt.isNull()))
        .watch();
  }

  Future<String> createLocal({
    required String tenantId,
    required String farmId,
    required String type,
    required String name,
    String lifecycleState = 'active',
    Map<String, dynamic> attrs = const {},
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    await _db.transaction(() async {
      await _db.into(_db.enterprises).insert(EnterprisesCompanion.insert(
            id: id,
            tenantId: tenantId,
            farmId: farmId,
            type: type,
            name: name,
            lifecycleState: Value(lifecycleState),
            attrsJson: Value(jsonEncode(attrs)),
            updatedAt: now,
            clientSeq: const Value(1),
          ));
      await _sync.enqueueMutation(
        table: 'enterprises_enterprise',
        rowId: id,
        op: 'insert',
        payload: {
          'farm': farmId,
          'type': type,
          'name': name,
          'lifecycle_state': lifecycleState,
          'attrs': attrs,
        },
        clientSeq: 1,
      );
    });
    return id;
  }

  Future<void> deleteEnterprise(String id) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await _db.transaction(() async {
      await (_db.update(_db.enterprises)..where((t) => t.id.equals(id))).write(
        EnterprisesCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          clientSeq: const Value(2), // Simple increment for delete
        ),
      );
      await _sync.enqueueMutation(
        table: 'enterprises_enterprise',
        rowId: id,
        op: 'delete',
        payload: {},
        clientSeq: 2,
      );
    });
  }

  Future<void> updateEnterprise({
    required String id,
    required String name,
    Map<String, dynamic>? attrs,
  }) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await _db.transaction(() async {
      await (_db.update(_db.enterprises)..where((t) => t.id.equals(id))).write(
        EnterprisesCompanion(
          name: Value(name),
          attrsJson: attrs != null ? Value(jsonEncode(attrs)) : const Value.absent(),
          updatedAt: Value(now),
          clientSeq: const Value(3), // Simple increment for update
        ),
      );
      await _sync.enqueueMutation(
        table: 'enterprises_enterprise',
        rowId: id,
        op: 'update',
        payload: {
          'name': name,
          if (attrs != null) 'attrs': attrs,
        },
        clientSeq: 3,
      );
    });
  }
}

final enterpriseRepositoryProvider = Provider<EnterpriseRepository>((ref) {
  return EnterpriseRepository(ref.watch(databaseProvider), ref.watch(syncEngineProvider));
});

final enterprisesByFarmProvider =
    StreamProvider.family<List<Enterprise>, String>((ref, farmId) {
  return ref.watch(enterpriseRepositoryProvider).watchByFarm(farmId);
});
