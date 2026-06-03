import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/database_provider.dart';
import '../../data/repositories/farm_repository.dart';
import '../../data/sync/sync_engine.dart';

/// Ensures the local Drift store is hydrated from the server before showing
/// "No farm yet." Critical after a wipe (sign-out → sign-in on same device),
/// because the user already has a farm server-side; we just lost the local copy.
class HydrateController {
  HydrateController(this._ref);
  final Ref _ref;

  /// If local has no farms, fetch from server. Idempotent; safe to call on
  /// every home mount.
  Future<void> ensureHydrated() async {
    final farms = await _ref.read(databaseProvider).select(
          _ref.read(databaseProvider).farms,
        ).get();
    if (farms.isNotEmpty) return;
    try {
      final fetched = await _ref.read(farmRepositoryProvider).hydrateFromServer();
      if (fetched > 0) {
        // Kick a pull to bring down enterprises + activities for the farm.
        unawaited(_ref.read(syncEngineProvider).requestSync());
      }
    } catch (_) {
      // Offline / 401 — UI will surface its own empty / re-auth states.
    }
  }
}

final hydrateControllerProvider = Provider<HydrateController>((ref) {
  return HydrateController(ref);
});
