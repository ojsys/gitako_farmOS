import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../remote/farms_api.dart';

/// An external contact tied to the farm — extension officer, vet, supplier or
/// buyer. Backed by the REST PartyViewSet (/api/parties/), tenant-scoped by the
/// X-Tenant-Id header, mirroring how staff is managed.
class Party {
  Party({
    required this.id,
    required this.name,
    required this.kind,
    required this.phone,
  });
  final String id;
  final String name;
  final String kind;
  final String phone;

  factory Party.fromJson(Map<String, dynamic> j) {
    final contact = j['contact_json'];
    final phone = contact is Map ? (contact['phone'] as String? ?? '') : '';
    return Party(
      id: j['id'] as String,
      name: j['name'] as String? ?? '',
      kind: j['kind'] as String? ?? 'officer',
      phone: phone,
    );
  }
}

class PartyRepository {
  PartyRepository(this._api);
  final FarmsApi _api;

  Future<List<Party>> listForFarm(String farmId) async {
    final rows = await _api.listParties();
    return [for (final r in rows) Party.fromJson(r)];
  }

  Future<void> create({
    required String name,
    required String kind,
    String phone = '',
  }) async {
    await _api.createParty({
      'name': name,
      'kind': kind,
      'contact_json': {'phone': phone},
    });
  }

  Future<void> update({
    required String partyId,
    required String name,
    required String kind,
    String phone = '',
  }) async {
    await _api.updateParty(partyId, {
      'name': name,
      'kind': kind,
      'contact_json': {'phone': phone},
    });
  }

  Future<void> delete(String partyId) async {
    await _api.deleteParty(partyId);
  }
}

final partyRepositoryProvider = Provider<PartyRepository>((ref) {
  return PartyRepository(ref.watch(farmsApiProvider));
});

final farmPartiesProvider =
    FutureProvider.family<List<Party>, String>((ref, farmId) {
  return ref.watch(partyRepositoryProvider).listForFarm(farmId);
});
