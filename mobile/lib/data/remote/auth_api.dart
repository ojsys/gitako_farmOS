import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

class OtpVerifyResult {
  OtpVerifyResult({required this.access, required this.refresh, required this.userId, required this.isNewUser});
  final String access;
  final String refresh;
  final String userId;
  final bool isNewUser;
}

class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  Future<void> requestOtp(String phone) async {
    await _dio.post('/api/auth/otp/request', data: {'phone': phone});
  }

  Future<OtpVerifyResult> verifyOtp(String phone, String code) async {
    final resp = await _dio.post('/api/auth/otp/verify', data: {'phone': phone, 'code': code});
    final data = resp.data as Map<String, dynamic>;
    return OtpVerifyResult(
      access: data['access'] as String,
      refresh: data['refresh'] as String,
      userId: data['user_id'] as String,
      isNewUser: data['is_new_user'] as bool,
    );
  }
}

final authApiProvider = Provider<AuthApi>((ref) => AuthApi(ref.watch(dioProvider)));
