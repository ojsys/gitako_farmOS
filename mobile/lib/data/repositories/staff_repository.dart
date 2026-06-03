import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../remote/farms_api.dart';

/// A person who can be attributed as the performer of an activity.
class StaffMember {
  StaffMember({
    required this.userId,
    required this.name,
    required this.phone,
    required this.role,
    required this.membershipId,
  });
  final String userId;
  final String name;
  final String phone;
  final String role;
  final String membershipId;

  String get label => name.isNotEmpty ? name : (phone.isNotEmpty ? phone : 'Unnamed');
  String get initials {
    if (name.isNotEmpty) {
      final parts = name.split(' ').where((p) => p.isNotEmpty).take(2);
      return parts.map((p) => p[0].toUpperCase()).join();
    }
    if (phone.length >= 2) return phone.substring(phone.length - 2);
    return '?';
  }
}

class StaffRepository {
  StaffRepository(this._api);
  final FarmsApi _api;

  Future<List<StaffMember>> listForFarm(String farmId) async {
    final raw = await _api.staff(farmId);
    return [
      for (final m in raw)
        StaffMember(
          userId: m.userId,
          name: m.userName,
          phone: m.userPhone,
          role: m.role,
          membershipId: m.id,
        ),
    ];
  }

  Future<void> remove(String farmId, String membershipId) async {
    await _api.removeStaff(farmId, membershipId);
  }

  Future<void> updateRole(String farmId, String membershipId, String role) async {
    await _api.updateStaff(farmId, membershipId, role);
  }

  Future<void> invite({
    required String farmId,
    required String phone,
    required String role,
    String fullName = '',
  }) async {
    await _api.invite(farmId: farmId, phone: phone, role: role, fullName: fullName);
  }
}

final staffRepositoryProvider = Provider<StaffRepository>((ref) {
  return StaffRepository(ref.watch(farmsApiProvider));
});

/// Caches the staff list per farm for the session. Pulls from the network on
/// first use; the picker UI re-uses the result without spamming the server.
final farmStaffProvider =
    FutureProvider.family<List<StaffMember>, String>((ref, farmId) {
  return ref.watch(staffRepositoryProvider).listForFarm(farmId);
});
