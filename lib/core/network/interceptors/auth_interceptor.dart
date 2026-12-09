import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import '../../../feats/auth/data/models/auth_response.dart';
import '../../storage/secure_storage_service.dart';
import '../../utils/jwt_utils.dart';
import '../api_endpoints.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(
    this._storage,
    this._trustedHost, {
    required Dio mainDio,
    required Dio refreshDio,
  }) : _mainDio = mainDio,
       _refreshDio = refreshDio;

  final SecureStorageService _storage;
  final String _trustedHost;
  final Dio _mainDio;
  final Dio _refreshDio;

  Completer<String?>? _refreshCompleter;

  static const String _retriedKey = '_auth_retried';

  static const Set<String> _publicPaths = {
    ApiEndpoints.login,
    ApiEndpoints.register,
    ApiEndpoints.google,
    ApiEndpoints.forgotPassword,
    ApiEndpoints.verifyOtp,
    ApiEndpoints.resetPassword,
    ApiEndpoints.refreshToken,
    ApiEndpoints.health,
  };

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final isPublic = _publicPaths.contains(options.path);
    final isTrustedHost = options.uri.host == _trustedHost;

    if (!isPublic && isTrustedHost) {
      var token = await _storage.readToken();
      if (token == null || JwtUtils.isExpired(token)) {
        token = await _refreshAccessToken();
      }
      if (token != null && token.isNotEmpty) {
        options.headers[ApiHeaders.authorization] =
            '${ApiHeaders.bearerPrefix}$token';
      }
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final isPublic = _publicPaths.contains(options.path);
    final isLogout = options.path == ApiEndpoints.logout;
    final isTrustedHost = options.uri.host == _trustedHost;
    final alreadyRetried = options.extra[_retriedKey] == true;
    final sentToken = options.headers.containsKey(ApiHeaders.authorization);

    if (err.response?.statusCode == 401 &&
        sentToken &&
        !isPublic &&
        !isLogout &&
        isTrustedHost &&
        !alreadyRetried) {
      final newToken = await _refreshAccessToken();
      if (newToken != null && newToken.isNotEmpty) {
        options.extra[_retriedKey] = true;
        options.headers[ApiHeaders.authorization] =
            '${ApiHeaders.bearerPrefix}$newToken';
        try {
          final response = await _mainDio.fetch<dynamic>(options);
          handler.resolve(response);
          return;
        } on DioException catch (retryErr) {
          handler.next(retryErr);
          return;
        }
      }
      await _storage.clearSession();
    }

    handler.next(err);
  }

  Future<String?> _refreshAccessToken() async {
    final active = _refreshCompleter;
    if (active != null) return active.future;

    final completer = Completer<String?>();
    _refreshCompleter = completer;

    try {
      final refreshToken = await _storage.readRefreshToken();
      if (refreshToken == null ||
          refreshToken.isEmpty ||
          JwtUtils.isExpired(refreshToken)) {
        await _storage.clearSession();
        completer.complete(null);
        return null;
      }

      final res = await _refreshDio.post<dynamic>(
        ApiEndpoints.refreshToken,
        data: {'refreshToken': refreshToken},
      );

      final map = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : null;
      if (map == null) {
        await _storage.clearSession();
        completer.complete(null);
        return null;
      }

      final parsed = AuthResponse.fromJson(map);
      final auth = parsed.data;
      if (!parsed.success ||
          auth == null ||
          auth.token.isEmpty ||
          JwtUtils.isExpired(auth.token)) {
        await _storage.clearSession();
        completer.complete(null);
        return null;
      }

      final nextRefresh = auth.refreshToken.isNotEmpty
          ? auth.refreshToken
          : refreshToken;
      final existingUserJson = await _storage.readUser();
      final nextUserJson = auth.user.role.isNotEmpty
          ? jsonEncode(auth.user.toJson())
          : (existingUserJson ?? jsonEncode(auth.user.toJson()));

      await _storage.saveSession(
        token: auth.token,
        refreshToken: nextRefresh,
        userJson: nextUserJson,
        isOriginalAdmin: auth.user.role == ApiRoles.admin ? true : null,
      );

      completer.complete(auth.token);
      return auth.token;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401 || code == 403) {
        await _storage.clearSession();
      }
      completer.complete(null);
      return null;
    } catch (_) {
      completer.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }
}
