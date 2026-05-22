import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/config.dart';

/// Configured Dio instance for the Gitako API.
///
/// Attaches the JWT access token from secure storage. Generated clients
/// (from `shared/openapi.yaml`) will use this Dio under the hood.
final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(secureStorageProvider);
  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Content-Type': 'application/json'},
  ));
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      final token = await storage.read(key: 'access_token');
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      final tenant = await storage.read(key: 'tenant_id');
      if (tenant != null && tenant.isNotEmpty) {
        options.headers['X-Tenant-Id'] = tenant;
      }
      final device = await storage.read(key: 'device_id');
      if (device != null && device.isNotEmpty) {
        options.headers['X-Device-Id'] = device;
      }
      handler.next(options);
    },
  ));
  return dio;
});

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});
