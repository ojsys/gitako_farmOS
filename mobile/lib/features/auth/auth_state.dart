import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/remote/api_client.dart';

/// Cached auth status. We don't decode the JWT — server is source of truth —
/// we only ask "do we have tokens locally?" and let API calls handle 401.
class AuthStatus {
  const AuthStatus({required this.signedIn, this.userId});
  final bool signedIn;
  final String? userId;
}

class AuthController extends StateNotifier<AuthStatus> {
  AuthController(this._storage) : super(const AuthStatus(signedIn: false)) {
    _hydrate();
  }

  final FlutterSecureStorage _storage;

  Future<void> _hydrate() async {
    final access = await _storage.read(key: 'access_token');
    final userId = await _storage.read(key: 'user_id');
    state = AuthStatus(signedIn: access != null && access.isNotEmpty, userId: userId);
  }

  Future<void> saveTokens({
    required String access,
    required String refresh,
    required String userId,
  }) async {
    await _storage.write(key: 'access_token', value: access);
    await _storage.write(key: 'refresh_token', value: refresh);
    await _storage.write(key: 'user_id', value: userId);
    state = AuthStatus(signedIn: true, userId: userId);
  }

  Future<void> signOut() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
    await _storage.delete(key: 'user_id');
    state = const AuthStatus(signedIn: false);
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthStatus>((ref) {
  return AuthController(ref.watch(secureStorageProvider));
});
