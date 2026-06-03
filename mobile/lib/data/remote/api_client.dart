import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/config.dart';

/// Log an API failure to the console (debug builds only). Surfaces the method,
/// path, HTTP status, the server's error body, and the Dio error type — so a
/// failing screen shows *why* in the logs instead of a bare DioException.
void _logApiError(DioException e) {
  if (!kDebugMode) return;
  final req = e.requestOptions;
  final status = e.response?.statusCode;
  developer.log(
    '${req.method} ${req.uri} → ${status ?? e.type.name}\n'
    'message: ${e.message ?? e.error}\n'
    'body: ${e.response?.data}',
    name: 'gitako.api',
    level: 1000, // SEVERE
  );
}

/// Public auth endpoints — never attach an Authorization header to these.
/// DRF runs authentication BEFORE permission checks, so a stale JWT will be
/// rejected even when the view allows anonymous (AllowAny), surfacing as
/// "Given token not valid for any token type" on a public endpoint.
const _publicPathPrefixes = <String>['/api/auth/otp/'];

bool _isPublic(String path) => _publicPathPrefixes.any(path.startsWith);

/// Configured Dio instance for the Gitako API.
///
/// Attaches the JWT access token from secure storage to non-public requests.
/// On a 401, tries to refresh the access token using the refresh token; if
/// the refresh fails (refresh expired / revoked), clears tokens and fires
/// the signed-out signal so the UI bounces to login.
final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(secureStorageProvider);
  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Content-Type': 'application/json'},
  ));
  // Bare Dio (no interceptors) used to refresh tokens without recursion.
  final refreshDio = Dio(BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Content-Type': 'application/json'},
  ));
  Future<String?>? inflightRefresh;

  Future<String?> refreshAccessToken() async {
    final refresh = await storage.read(key: 'refresh_token');
    if (refresh == null || refresh.isEmpty) return null;
    try {
      final resp = await refreshDio.post<Map<String, dynamic>>(
        '/api/auth/token/refresh',
        data: {'refresh': refresh},
      );
      final access = resp.data?['access'] as String?;
      if (access != null && access.isNotEmpty) {
        await storage.write(key: 'access_token', value: access);
        // SimpleJWT issues a new refresh token only when ROTATE_REFRESH_TOKENS
        // is on; honour it if present.
        final newRefresh = resp.data?['refresh'] as String?;
        if (newRefresh != null && newRefresh.isNotEmpty) {
          await storage.write(key: 'refresh_token', value: newRefresh);
        }
        return access;
      }
    } on DioException {
      // fall through to sign-out
    }
    return null;
  }

  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      if (!_isPublic(options.path)) {
        final token = await storage.read(key: 'access_token');
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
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
    onError: (e, handler) async {
      _logApiError(e);
      final req = e.requestOptions;
      // Skip refresh logic for the refresh endpoint itself and public endpoints.
      final isRefreshCall = req.path.endsWith('/api/auth/token/refresh');
      if (e.response?.statusCode != 401 || isRefreshCall || _isPublic(req.path)) {
        handler.next(e);
        return;
      }
      // Don't retry twice for the same request.
      if (req.extra['retried_after_refresh'] == true) {
        await _signOut(storage, ref);
        handler.next(e);
        return;
      }
      // Coalesce concurrent refresh attempts so we hit the endpoint once.
      inflightRefresh ??= refreshAccessToken().whenComplete(() {
        inflightRefresh = null;
      });
      final newAccess = await inflightRefresh;
      if (newAccess == null) {
        await _signOut(storage, ref);
        handler.next(e);
        return;
      }
      // Replay the original request with the new token.
      req.extra['retried_after_refresh'] = true;
      req.headers['Authorization'] = 'Bearer $newAccess';
      try {
        final retried = await dio.fetch<dynamic>(req);
        handler.resolve(retried);
      } on DioException catch (retryError) {
        handler.next(retryError);
      }
    },
  ));
  return dio;
});

Future<void> _signOut(FlutterSecureStorage storage, Ref ref) async {
  await storage.delete(key: 'access_token');
  await storage.delete(key: 'refresh_token');
  await storage.delete(key: 'user_id');
  ref.read(signedOutSignalProvider.notifier).state++;
}

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

/// Incremented every time the server returns 401 on a protected endpoint.
/// Routes / screens that depend on auth can listen and redirect.
final signedOutSignalProvider = StateProvider<int>((_) => 0);
