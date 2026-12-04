import 'package:dio/dio.dart';
import '../../storage/secure_storage_service.dart';
import '../../utils/jwt_utils.dart';
import '../api_endpoints.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage, this._trustedHost);

  final SecureStorageService _storage;
  final String _trustedHost;

  static const Set<String> _publicPaths = {
    ApiEndpoints.login,
    ApiEndpoints.register,
    ApiEndpoints.google,
    ApiEndpoints.forgotPassword,
    ApiEndpoints.verifyOtp,
    ApiEndpoints.resetPassword,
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
      final token = await _storage.readToken();
      if (token != null) {
        if (JwtUtils.isExpired(token)) {
          await _storage.clearSession();
        } else {
          options.headers[ApiHeaders.authorization] =
              '${ApiHeaders.bearerPrefix}$token';
        }
      }
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final sentToken = err.requestOptions.headers.containsKey(
      ApiHeaders.authorization,
    );
    if (err.response?.statusCode == 401 && sentToken) {
      await _storage.clearSession();
    }
    handler.next(err);
  }
}
