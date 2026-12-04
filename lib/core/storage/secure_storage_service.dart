import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/jwt_utils.dart';

class SecureStorageService {
  SecureStorageService(this._storage);

  final FlutterSecureStorage _storage;

  static const String _tokenKey = 'auth_token';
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
    required String userJson,
    bool? isOriginalAdmin,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _userKey, value: userJson);
    if (isOriginalAdmin != null) {
      await _storage.write(
        key: _isOriginalAdminKey,
        value: isOriginalAdmin ? 'true' : 'false',
      );
    }
  }

  Future<String?> readToken() => _safeRead(_tokenKey);

  Future<String?> readUser() => _safeRead(_userKey);

  Future<bool> isOriginalAdmin() async {
    final val = await _safeRead(_isOriginalAdminKey);
    return val == 'true';
  }

  Future<bool> hasValidSession() async {
    final token = await readToken();
    if (token == null) return false;
    if (JwtUtils.isExpired(token)) {
      await clearSession();
      return false;
    }
    return true;
  }

  Future<void> clearSession() async {
    try {
      await _storage.delete(key: _tokenKey);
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
