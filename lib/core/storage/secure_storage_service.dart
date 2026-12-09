import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/jwt_utils.dart';

class SecureStorageService {
  SecureStorageService(this._storage);

  final FlutterSecureStorage _storage;

  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'auth_refresh_token';
  static const String _userKey = 'auth_user';
  static const String _isOriginalAdminKey = 'is_original_admin';

  static const FlutterSecureStorage defaultStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  Future<void> saveSession({
    required String token,
    String? refreshToken,
    required String userJson,
    bool? isOriginalAdmin,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
    }
    await _storage.write(key: _userKey, value: userJson);
    if (isOriginalAdmin != null) {
      await _storage.write(
        key: _isOriginalAdminKey,
        value: isOriginalAdmin ? 'true' : 'false',
      );
    }
  }

  Future<String?> readToken() => _safeRead(_tokenKey);

  Future<String?> readRefreshToken() => _safeRead(_refreshTokenKey);

  Future<String?> readUser() => _safeRead(_userKey);

  Future<bool> isOriginalAdmin() async {
    final val = await _safeRead(_isOriginalAdminKey);
    return val == 'true';
  }

  Future<bool> hasValidSession() async {
    final token = await readToken();
    if (token != null && !JwtUtils.isExpired(token)) {
      return true;
    }
    final refreshToken = await readRefreshToken();
    if (refreshToken != null && !JwtUtils.isExpired(refreshToken)) {
      return true;
    }
    await clearSession();
    return false;
  }

  Future<void> clearSession() async {
    try {
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _refreshTokenKey);
      await _storage.delete(key: _userKey);
      await _storage.delete(key: _isOriginalAdminKey);
    } catch (_) {}
  }

  Future<String?> _safeRead(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      await clearSession();
      return null;
    }
  }
}
