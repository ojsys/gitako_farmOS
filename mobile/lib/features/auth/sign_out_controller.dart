import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/database_provider.dart';
import '../../data/sync/sync_engine.dart';
import 'auth_state.dart';

/// Encapsulates the full sign-out sequence so the UI can call a single async
/// method and let it handle outbox draining + local-data wipe + token clear.
class SignOutController {
  SignOutController(this._ref);
  final Ref _ref;

  /// Returns the number of outbox entries waiting to push.
  Future<int> pendingCount() {
    return _ref.read(databaseProvider).outboxDao.count();
  }

  /// Best-effort sync, then wipe everything. Pass [pushFirst]=false to skip
  /// the sync attempt and just sign out (records on this phone will be lost
  /// unless they already synced).
  Future<void> signOut({required bool pushFirst}) async {
    final engine = _ref.read(syncEngineProvider);
    if (pushFirst) {
      // Best-effort: if the server isn't reachable, status will be offline /
      // error and we proceed anyway — the user already accepted the risk.
      try {
        await engine.requestSync();
      } catch (_) {/* swallow — confirmed risk */}
    }
    engine.setTenant(null);
    final db = _ref.read(databaseProvider);
    await db.wipeUserData();
    await _ref.read(authControllerProvider.notifier).signOut();
  }
}

final signOutControllerProvider = Provider<SignOutController>((ref) {
  return SignOutController(ref);
});
