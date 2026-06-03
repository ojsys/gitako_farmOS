import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart';

import '../local/database.dart';
import '../local/database_provider.dart';
import '../sync/sync_engine.dart';

class BlockRepository {
  BlockRepository(this._db, this._sync);
  final AppDatabase _db;
  final SyncEngine _sync;
  final _uuid = const Uuid();

  Stream<List<FarmBlock>> watchBlocks(String farmId) {
    return (_db.select(_db.farmBlocks)
          ..where((t) => t.farmId.equals(farmId) & t.deletedAt.isNull()))
        .watch();
  }

  Stream<List<Obstacle>> watchObstacles(String blockId) {
    return (_db.select(_db.obstacles)
          ..where((t) => t.blockId.equals(blockId) & t.deletedAt.isNull()))
        .watch();
  }

  Future<void> createBlock({
    required String tenantId,
    required String farmId,
    required String name,
    required double areaHa,
    String? cropType,
    String status = 'good',
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().toUtc().toIso8601String();

    await _db.transaction(() async {
      await _db.into(_db.farmBlocks).insert(FarmBlocksCompanion.insert(
            id: id,
            tenantId: tenantId,
            farmId: farmId,
            name: name,
            areaHa: Value(areaHa),
            cropType: Value(cropType),
            status: Value(status),
            updatedAt: now,
            clientSeq: const Value(1),
          ));

      await _sync.enqueueMutation(
        table: 'farms_farmblock',
        rowId: id,
        op: 'insert',
        payload: {
          'farm': farmId,
          'name': name,
          'area_ha': areaHa,
          'crop_type': cropType,
          'status': status,
        },
        clientSeq: 1,
      );
    });
  }

  Future<void> deleteBlock(String id) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await _db.transaction(() async {
      await (_db.update(_db.farmBlocks)..where((t) => t.id.equals(id))).write(
        FarmBlocksCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          clientSeq: const Value(2),
        ),
      );
      await _sync.enqueueMutation(
        table: 'farms_farmblock',
        rowId: id,
        op: 'delete',
        payload: {},
        clientSeq: 2,
      );
    });
  }
}

final blockRepositoryProvider = Provider((ref) {
  return BlockRepository(
    ref.watch(databaseProvider),
    ref.watch(syncEngineProvider),
  );
});

final blocksProvider = StreamProvider.family<List<FarmBlock>, String>((ref, farmId) {
  return ref.watch(blockRepositoryProvider).watchBlocks(farmId);
});

final obstaclesProvider = StreamProvider.family<List<Obstacle>, String>((ref, blockId) {
  return ref.watch(blockRepositoryProvider).watchObstacles(blockId);
});
