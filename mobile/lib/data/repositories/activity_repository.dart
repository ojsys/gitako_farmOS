import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart' as uuid_pkg;

import '../local/database.dart';
import '../local/database_provider.dart';
import '../sync/sync_engine.dart';
import 'inventory_repository.dart';

class ActivityRepository {
  ActivityRepository(this._db, this._sync, this._inventory);
  final AppDatabase _db;
  final SyncEngine _sync;
  final InventoryRepository _inventory;
  static const _uuid = uuid_pkg.Uuid();

  /// All activities for a farm — joined to enterprise to drive home + records.
  Stream<List<ActivityWithEnterprise>> watchByFarm(String farmId) {
    final query = _db.select(_db.activities).join([
      innerJoin(_db.enterprises, _db.enterprises.id.equalsExp(_db.activities.enterpriseId)),
    ])
      ..where(_db.activities.deletedAt.isNull() & _db.enterprises.farmId.equals(farmId))
      ..orderBy([OrderingTerm.desc(_db.activities.occurredAt)]);

    return query.watch().map((rows) {
      return rows
          .map((row) => ActivityWithEnterprise(
                activity: row.readTable(_db.activities),
                enterprise: row.readTable(_db.enterprises),
              ))
          .toList();
    });
  }

  /// Today's activities only (local day).
  Stream<List<ActivityWithEnterprise>> watchTodayByFarm(String farmId) {
    return watchByFarm(farmId).map((rows) {
      final today = _today();
      return rows.where((r) {
        final at = DateTime.tryParse(r.activity.occurredAt)?.toLocal();
        if (at == null) return false;
        return at.year == today.year && at.month == today.month && at.day == today.day;
      }).toList();
    });
  }

  Future<String> createLocal({
    required String tenantId,
    required String enterpriseId,
    required String type,
    required DateTime occurredAt,
    String notes = '',
    int costKobo = 0,
    double? lat,
    double? lng,
    List<String> photoKeys = const [],
    Map<String, dynamic> attrs = const {},
    String? actorUserId,
    String? performedByUserId,
    String weather = '',
    List<ActivityInventoryIssue> inventoryIssues = const [],
    String? taskId,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    final occurredIso = occurredAt.toUtc().toIso8601String();

    await _db.transaction(() async {
      await _db.into(_db.activities).insert(ActivitiesCompanion.insert(
            id: id,
            tenantId: tenantId,
            enterpriseId: enterpriseId,
            type: type,
            actorUserId: Value(actorUserId),
            performedByUserId: Value(performedByUserId),
            occurredAt: occurredIso,
            weather: Value(weather),
            gpsLat: Value(lat),
            gpsLng: Value(lng),
            photoKeysJson: Value(jsonEncode(photoKeys)),
            costKobo: Value(costKobo),
            notes: Value(notes),
            attrsJson: Value(jsonEncode(attrs)),
            updatedAt: now,
            clientSeq: const Value(1),
          ));
      await _sync.enqueueMutation(
        table: 'activities_activity',
        rowId: id,
        op: 'insert',
        payload: {
          'enterprise': enterpriseId,
          'type': type,
          'occurred_at': occurredIso,
          if (weather.isNotEmpty) 'weather': weather,
          if (performedByUserId != null && performedByUserId.isNotEmpty)
            'performed_by': performedByUserId,
          'notes': notes,
          'cost_kobo': costKobo,
          if (lat != null && lng != null) 'gps_point': {'lat': lat, 'lng': lng},
          'photo_keys': photoKeys,
          'attrs': attrs,
          if (taskId != null) 'completed_task': taskId,
        },
        clientSeq: 1,
      );

      // Emit one `issue` movement per inventory pick the user made on the
      // Speak screen. They land in the outbox alongside the activity so the
      // whole batch flushes atomically on the next sync push.
      for (final issue in inventoryIssues) {
        if (issue.qty <= 0) continue;
        await _inventory.recordMovement(
          tenantId: tenantId,
          itemId: issue.itemId,
          storeId: issue.storeId,
          op: 'issue',
          qty: issue.qty,
          refActivityId: id,
          notes: issue.notes,
          occurredAt: occurredAt,
        );
      }
    });
    return id;
  }

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
}

class ActivityWithEnterprise {
  ActivityWithEnterprise({required this.activity, required this.enterprise});
  final Activity activity;
  final Enterprise enterprise;
}

/// One inventory deduction caused by an activity. We pass these into
/// `createLocal` instead of letting it reach into RecordState directly so the
/// repository stays UI-agnostic and testable.
class ActivityInventoryIssue {
  const ActivityInventoryIssue({
    required this.itemId,
    required this.storeId,
    required this.qty,
    this.notes = '',
  });
  final String itemId;
  final String storeId;
  final double qty;
  final String notes;
}

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return ActivityRepository(
    ref.watch(databaseProvider),
    ref.watch(syncEngineProvider),
    ref.watch(inventoryRepositoryProvider),
  );
});

final todayActivitiesProvider =
    StreamProvider.family<List<ActivityWithEnterprise>, String>((ref, farmId) {
  return ref.watch(activityRepositoryProvider).watchTodayByFarm(farmId);
});
