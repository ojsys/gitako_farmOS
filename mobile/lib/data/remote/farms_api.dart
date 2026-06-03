import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// Server-side Farm + StaffMembership + Party operations.
///
/// These don't go through the sync push/pull pipe because farm creation has
/// special semantics — server stamps owner=request.user and atomically creates
/// the owner StaffMembership. Sync is reserved for high-volume operational
/// data (enterprises, activities, transactions, inventory movements).
class FarmDto {
  FarmDto({
    required this.id,
    required this.name,
    required this.region,
    required this.addressText,
    this.lat,
    this.lng,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String region;
  final String addressText;
  final double? lat;
  final double? lng;
  final String updatedAt;

  factory FarmDto.fromJson(Map<String, dynamic> j) {
    final loc = j['location'];
    return FarmDto(
      id: j['id'] as String,
      name: j['name'] as String? ?? '',
      region: j['region'] as String? ?? '',
      addressText: j['address_text'] as String? ?? '',
      lat: loc is Map ? (loc['lat'] as num?)?.toDouble() : null,
      lng: loc is Map ? (loc['lng'] as num?)?.toDouble() : null,
      updatedAt: j['updated_at'] as String? ?? DateTime.now().toIso8601String(),
    );
  }
}

class MembershipDto {
  MembershipDto({
    required this.id,
    required this.userId,
    required this.farmId,
    required this.role,
    required this.userPhone,
    required this.userName,
    required this.invitedAt,
    this.acceptedAt,
  });

  final String id;
  final String userId;
  final String farmId;
  final String role;
  final String userPhone;
  final String userName;
  final String invitedAt;
  final String? acceptedAt;

  factory MembershipDto.fromJson(Map<String, dynamic> j) => MembershipDto(
        id: j['id'] as String,
        userId: j['user'] as String? ?? '',
        farmId: j['farm'] as String? ?? '',
        role: j['role'] as String? ?? 'viewer',
        userPhone: j['user_phone'] as String? ?? '',
        userName: j['user_name'] as String? ?? '',
        invitedAt: j['invited_at'] as String? ?? DateTime.now().toIso8601String(),
        acceptedAt: j['accepted_at'] as String?,
      );
}

class FarmsApi {
  FarmsApi(this._dio);
  final Dio _dio;

  Future<List<FarmDto>> list() async {
    final resp = await _dio.get('/api/farms/');
    final data = resp.data;
    final rows = (data is Map && data.containsKey('results')) ? data['results'] : data;
    return [
      for (final raw in (rows as List).cast<Map<String, dynamic>>())
        FarmDto.fromJson(raw),
    ];
  }

  Future<FarmDto> create({
    required String name,
    double? lat,
    double? lng,
    String region = '',
    String addressText = '',
  }) async {
    final resp = await _dio.post(
      '/api/farms/',
      data: {
        'name': name,
        if (lat != null && lng != null) 'location': {'lat': lat, 'lng': lng},
        'region': region,
        'address_text': addressText,
      },
    );
    return FarmDto.fromJson(resp.data as Map<String, dynamic>);
  }

  Future<MembershipDto> invite({
    required String farmId,
    required String phone,
    required String role,
    String fullName = '',
  }) async {
    final resp = await _dio.post(
      // Trailing slash required — DRF DefaultRouter uses it, and Django can't
      // auto-redirect a POST, so the slash-less URL silently fails the invite.
      '/api/farms/$farmId/invite/',
      data: {'phone': phone, 'role': role, 'full_name': fullName},
    );
    return MembershipDto.fromJson(resp.data as Map<String, dynamic>);
  }

  Future<List<MembershipDto>> staff(String farmId) async {
    final resp = await _dio.get('/api/farms/$farmId/staff/');
    final data = resp.data;
    final rows = (data is Map && data.containsKey('results')) ? data['results'] : data;
    return [
      for (final raw in (rows as List).cast<Map<String, dynamic>>())
        MembershipDto.fromJson(raw),
    ];
  }

  Future<void> removeStaff(String farmId, String membershipId) async {
    await _dio.delete('/api/farms/$farmId/staff/$membershipId/');
  }

  Future<MembershipDto> updateStaff(String farmId, String membershipId, String role) async {
    final resp = await _dio.patch(
      '/api/farms/$farmId/staff/$membershipId/',
      data: {'role': role},
    );
    return MembershipDto.fromJson(resp.data as Map<String, dynamic>);
  }

  // ---------- Parties ----------
  // PartyViewSet is tenant-scoped via the X-Tenant-Id header (attached by the
  // dio interceptor), so these hit the flat /api/parties/ collection.

  Future<List<Map<String, dynamic>>> listParties() async {
    final resp = await _dio.get('/api/parties/');
    final data = resp.data;
    final rows = (data is Map && data.containsKey('results')) ? data['results'] : data;
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createParty(Map<String, dynamic> party) async {
    final resp = await _dio.post('/api/parties/', data: party);
    return resp.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateParty(String partyId, Map<String, dynamic> party) async {
    final resp = await _dio.patch('/api/parties/$partyId/', data: party);
    return resp.data as Map<String, dynamic>;
  }

  Future<void> deleteParty(String partyId) async {
    await _dio.delete('/api/parties/$partyId/');
  }
}

final farmsApiProvider = Provider<FarmsApi>((ref) => FarmsApi(ref.watch(dioProvider)));
