import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// The signed-in user's profile (/api/auth/me).
class MeDto {
  MeDto({
    required this.id,
    required this.phone,
    required this.fullName,
    required this.email,
    required this.preferredLanguage,
  });

  final String id;
  final String phone;
  final String fullName;
  final String email;
  final String preferredLanguage;

  String get displayName => fullName.isNotEmpty ? fullName : phone;

  factory MeDto.fromJson(Map<String, dynamic> j) => MeDto(
        id: j['id'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        fullName: j['full_name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        preferredLanguage: j['preferred_language'] as String? ?? 'en',
      );
}

class AccountApi {
  AccountApi(this._dio);
  final Dio _dio;

  Future<MeDto> me() async {
    final resp = await _dio.get('/api/auth/me');
    return MeDto.fromJson(resp.data as Map<String, dynamic>);
  }

  Future<MeDto> updateMe({String? fullName, String? email, String? preferredLanguage}) async {
    final resp = await _dio.patch('/api/auth/me', data: {
      if (fullName != null) 'full_name': fullName,
      if (email != null) 'email': email,
      if (preferredLanguage != null) 'preferred_language': preferredLanguage,
    });
    return MeDto.fromJson(resp.data as Map<String, dynamic>);
  }
}

final accountApiProvider = Provider<AccountApi>((ref) => AccountApi(ref.watch(dioProvider)));

/// Current user profile. Cached; invalidate after editing.
final meProvider = FutureProvider<MeDto>((ref) => ref.watch(accountApiProvider).me());
