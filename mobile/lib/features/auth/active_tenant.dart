import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/database.dart';
import '../../data/remote/api_client.dart';
import '../../data/repositories/farm_repository.dart';
import '../../data/sync/sync_engine.dart';

/// The active tenant for the signed-in user. v1 picks the most-recent farm
/// the user is a member of (which after onboarding is the one they just made).
/// Multi-farm switching lands when we ship the "More" menu's farm-switcher.
final activeFarmProvider = Provider<AsyncValue<Farm?>>((ref) {
  final asyncFarms = ref.watch(myFarmsProvider);
  return asyncFarms.whenData((farms) => farms.isEmpty ? null : farms.first);
});

/// Side effect: whenever the active farm changes, tell the sync engine and
/// persist the tenant id to secure storage so the Dio interceptor can attach
/// `X-Tenant-Id` on every authed request (the backend requires it for every
/// tenant-scoped endpoint).
final tenantBinderProvider = Provider<void>((ref) {
  final engine = ref.watch(syncEngineProvider);
  final storage = ref.watch(secureStorageProvider);
  ref.listen<AsyncValue<Farm?>>(activeFarmProvider, (_, next) {
    final farm = next.asData?.value;
    engine.setTenant(farm?.id);
    if (farm == null) {
      storage.delete(key: 'tenant_id');
    } else {
      storage.write(key: 'tenant_id', value: farm.id);
    }
  }, fireImmediately: true);
});
