import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// Authentication channel — keep this isomorphic with the server's two paths.
enum AuthChannel { phone, email }

class OtpVerifyResult {
  OtpVerifyResult({
    required this.access,
    required this.refresh,
    required this.userId,
    required this.isNewUser,
  });
  final String access;
  final String refresh;
  final String userId;
  final bool isNewUser;
}

class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  Future<void> requestOtp({required String recipient, required AuthChannel channel}) async {
    await _dio.post('/api/auth/otp/request', data: _payload(recipient, channel));
  }

  Future<OtpVerifyResult> verifyOtp({
    required String recipient,
    required AuthChannel channel,
    required String code,
  }) async {
    final resp = await _dio.post(
      '/api/auth/otp/verify',
      data: {..._payload(recipient, channel), 'code': code},
    );
    final data = resp.data as Map<String, dynamic>;
    return OtpVerifyResult(
      access: data['access'] as String,
      refresh: data['refresh'] as String,
      userId: data['user_id'] as String,
      isNewUser: data['is_new_user'] as bool,
    );
  }

  Map<String, dynamic> _payload(String recipient, AuthChannel channel) {
    return channel == AuthChannel.phone
        ? {'phone': recipient}
        : {'email': recipient};
  }
}

final authApiProvider = Provider<AuthApi>((ref) => AuthApi(ref.watch(dioProvider)));
