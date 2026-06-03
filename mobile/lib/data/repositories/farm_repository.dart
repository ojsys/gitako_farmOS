import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local/database.dart';
import '../local/database_provider.dart';
import '../remote/farms_api.dart';

/// Farm + StaffMembership writes go through REST (not the sync engine).
///
/// Why: farm creation has special server-side semantics — it atomically
/// creates an owner StaffMembership, stamps owner=request.user, and is the
/// root of the tenant scope itself. The sync pipe is reserved for
/// operational data (Enterprise, Activity, future Transaction / Inventory).
class FarmRepository {
  FarmRepository(this._db, this._api);

  final AppDatabase _db;
  final FarmsApi _api;

  Stream<List<Farm>> watchMyFarms() {
    return (_db.select(_db.farms)..where((t) => t.deletedAt.isNull())).watch();
  }

  Future<Farm?> findById(String id) {
    return (_db.select(_db.farms)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Fetch all farms the signed-in user belongs to and mirror them locally.
  /// Used on first login after a wipe so the user sees their existing farms.
  Future<int> hydrateFromServer() async {
    final remote = await _api.list();
    await _db.transaction(() async {
      for (final r in remote) {
        await _db.into(_db.farms).insertOnConflictUpdate(FarmsCompanion.insert(
              id: r.id,
              name: r.name,
              ownerUserId: '',
              locationLat: Value(r.lat),
              locationLng: Value(r.lng),
              addressText: Value(r.addressText),
              region: Value(r.region),
              updatedAt: r.updatedAt,
            ));
      }
    });
    return remote.length;
  }

  /// Create a farm both on the server and locally. The server is the source
  /// of truth — the local row mirrors the response (server id + timestamps).
  Future<String> createFarm({
    required String name,
    double? lat,
    double? lng,
    String addressText = '',
    String region = '',
  }) async {
    final created = await _api.create(
      name: name, lat: lat, lng: lng, region: region, addressText: addressText,
    );
    await _db.into(_db.farms).insertOnConflictUpdate(FarmsCompanion.insert(
          id: created.id,
          name: created.name,
          ownerUserId: '',
          locationLat: Value(created.lat),
          locationLng: Value(created.lng),
          addressText: Value(created.addressText),
          region: Value(created.region),
          updatedAt: created.updatedAt,
        ));
    return created.id;
  }

  Future<void> inviteStaff({
    required String farmId,
    required String phone,
    required String role,
    String fullName = '',
  }) async {
    final m = await _api.invite(
      farmId: farmId, phone: phone, role: role, fullName: fullName,
    );
    await _db.into(_db.staffMemberships).insertOnConflictUpdate(
          StaffMembershipsCompanion.insert(
            id: m.id,
            userId: m.userId,
            farmId: m.farmId,
            role: m.role,
            userPhone: Value(m.userPhone),
            userName: Value(m.userName),
            invitedAt: m.invitedAt,
            acceptedAt: Value(m.acceptedAt),
            updatedAt: m.invitedAt,
          ),
        );
  }

  /// Decode the boundary as GeoJSON if present.
  static Map<String, dynamic>? decodeBoundary(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}

final farmRepositoryProvider = Provider<FarmRepository>((ref) {
  return FarmRepository(ref.watch(databaseProvider), ref.watch(farmsApiProvider));
});

final myFarmsProvider = StreamProvider<List<Farm>>((ref) {
  return ref.watch(farmRepositoryProvider).watchMyFarms();
});
