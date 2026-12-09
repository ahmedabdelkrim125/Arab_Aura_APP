import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_caller.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/utils/jwt_utils.dart';
import '../api/auth_api.dart';
import '../models/auth_requests.dart';
import '../models/auth_response.dart';
import '../models/user_model.dart';
import 'auth_repo.dart';

class AuthRepoImpl implements AuthRepo {
  AuthRepoImpl(this._api, this._dio, this._caller, this._storage);

  final AuthApi _api;
  final Dio _dio;
  final ApiCaller _caller;
  final SecureStorageService _storage;

  String _normalizeEmail(String email) =>
      Validators.cleanEmail(email).toLowerCase();

  /// `android` / `ios` as expected by the API; null on other platforms so the
  /// field is simply omitted.
  String? get _deviceType => switch (defaultTargetPlatform) {
    TargetPlatform.android => ApiDeviceTypes.android,
    TargetPlatform.iOS => ApiDeviceTypes.ios,
    _ => null,
  };

  String? _clean(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  @override
  Future<ApiResult<UserModel>> login({
    required String email,
    required String password,
  }) async {
    final result = await _caller.call(
      () => _api.login(
        LoginRequest(
          email: _normalizeEmail(email),
          password: Validators.cleanSecret(password),
          deviceType: _deviceType,
        ),
      ),
    );
    return _handleAuth(result);
  }

  @override
  Future<ApiResult<UserModel>> googleLogin({
    required String email,
    required String name,
    String role = 'customer',
  }) async {
    final result = await _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.google,
        data: {
          'email': _normalizeEmail(email),
          'name': name.trim(),
          'role': role,
        },
      );
      return AuthResponse.fromJson(res.data as Map<String, dynamic>);
    });
    return _handleAuth(result);
  }

  @override
  Future<ApiResult<UserModel>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
    String? nationalId,
    String? brandName,
  }) async {
    final result = await _caller.call(
      () => _api.register(
        RegisterRequest(
          name: name.trim(),
          email: _normalizeEmail(email),
          password: Validators.cleanSecret(password),
          phone: phone.trim(),
          role: role,
          nationalId: _clean(nationalId),
          brandName: _clean(brandName),
        ),
      ),
    );
    return _handleAuth(result);
  }

  @override
  Future<ApiResult<String>> forgotPassword({
    required String identifier,
    required String method,
  }) async {
    final clean = identifier.trim();
    final isEmail = method == 'email';
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.forgotPassword,
        data: {
          'identifier': isEmail ? _normalizeEmail(clean) : clean,
          if (isEmail) 'email': _normalizeEmail(clean) else 'phone': clean,
          'method': method,
        },
      );
      final map = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      return (map['message'] as String?) ?? '';
    });
  }

  @override
  Future<ApiResult<String>> verifyOtp({
    required String identifier,
    required String otpCode,
  }) async {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.verifyOtp,
        data: {'identifier': identifier.trim(), 'otpCode': otpCode.trim()},
      );
      final map = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      return (map['message'] as String?) ?? '';
    });
  }

  @override
  Future<ApiResult<String>> resetPassword({
    required String identifier,
    required String otpCode,
    required String newPassword,
  }) async {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.resetPassword,
        data: {
          'identifier': identifier.trim(),
          'otpCode': otpCode.trim(),
          'newPassword': newPassword,
        },
      );
      final map = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      return (map['message'] as String?) ?? '';
    });
  }

  @override
  Future<ApiResult<UserModel>> updateProfile({
    String? name,
    String? phone,
    String? avatar,
    String? newPassword,
    Map<String, String>? socialLinks,
  }) async {
    final payload = <String, dynamic>{
      if (_clean(name) != null) 'name': _clean(name),
      if (_clean(phone) != null) 'phone': _clean(phone),
      if (avatar != null) 'avatar': avatar,
      if (_clean(newPassword) != null) 'newPassword': newPassword,
      if (socialLinks != null) 'socialLinks': socialLinks,
    };

    final result = await _caller.call(() async {
      final res = await _dio.put<dynamic>(ApiEndpoints.profile, data: payload);
      return UserResponse.fromJson(res.data as Map<String, dynamic>);
    });

    switch (result) {
      case ApiFailure<UserResponse>(:final failure):
        return ApiFailure<UserModel>(failure);
      case ApiSuccess<UserResponse>(:final data):
        final user = data.data;
        if (!data.success || user == null) {
          return ApiFailure<UserModel>(
            Failure(type: FailureType.server, serverMessage: data.message),
          );
        }
        try {
          final token = await _storage.readToken();
          if (token != null) {
            await _storage.saveSession(
              token: token,
              userJson: jsonEncode(user.toJson()),
            );
          }
        } catch (error) {
          if (kDebugMode) debugPrint('Profile save failed: $error');
        }
        return ApiSuccess<UserModel>(user);
    }
  }

  @override
  Future<ApiResult<void>> registerDeviceToken({
    required String deviceToken,
    required String deviceType,
  }) async {
    final result = await _caller.call(
      () => _api.registerDeviceToken(
        DeviceTokenRequest(deviceToken: deviceToken, deviceType: deviceType),
      ),
    );
    return result.fold<ApiResult<void>>(
      (failure) => ApiFailure<void>(failure),
      (_) => const ApiSuccess<void>(null),
    );
  }

  @override
  Future<ApiResult<UserModel>> getProfile() async {
    final result = await _caller.call(() => _api.me());
    return result.fold<ApiResult<UserModel>>(
      (failure) => ApiFailure<UserModel>(failure),
      (response) {
        final user = response.data;
        if (!response.success || user == null) {
          return ApiFailure<UserModel>(
            Failure(type: FailureType.server, serverMessage: response.message),
          );
        }
        return ApiSuccess<UserModel>(user);
      },
    );
  }

  @override
  Future<bool> hasSession() => _storage.hasValidSession();

  @override
  Future<bool> isOriginalAdmin() => _storage.isOriginalAdmin();

  @override
  Future<UserModel?> getSavedUser() async {
    if (!await _storage.hasValidSession()) return null;
    final raw = await _storage.readUser();
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final user = UserModel.fromJson(decoded);
      return user.role.isEmpty ? null : user;
    } catch (_) {
      await _storage.clearSession();
      return null;
    }
  }

  @override
  Future<UserModel?> refreshSavedUser() async {
    if (!await _storage.hasValidSession()) return null;
    final result = await getProfile();
    final user = result.fold<UserModel?>((_) => null, (user) => user);
    if (user == null) return null;
    try {
      final token = await _storage.readToken();
      if (token != null) {
        await _storage.saveSession(
          token: token,
          userJson: jsonEncode(user.toJson()),
          isOriginalAdmin: user.role == ApiRoles.admin ? true : null,
        );
      }
    } catch (error) {
      if (kDebugMode) debugPrint('Profile save failed: $error');
    }
    return user;
  }

  @override
  Future<void> logout() async {
    try {
      final token = await _storage.readToken();
      final refreshToken = await _storage.readRefreshToken();
      if (token != null && token.isNotEmpty) {
        await _dio
            .post<dynamic>(
              ApiEndpoints.logout,
              data: {
                if (refreshToken != null && refreshToken.isNotEmpty)
                  'refreshToken': refreshToken,
              },
            )
            .timeout(const Duration(seconds: 2));
      }
    } catch (_) {
    } finally {
      await _storage.clearSession();
    }
  }

  Future<ApiResult<UserModel>> _handleAuth(
    ApiResult<AuthResponse> result,
  ) async {
    switch (result) {
      case ApiFailure<AuthResponse>(:final failure):
        return ApiFailure<UserModel>(failure);
      case ApiSuccess<AuthResponse>(:final data):
        final auth = data.data;
        final validToken =
            auth != null &&
            auth.token.isNotEmpty &&
            !JwtUtils.isExpired(auth.token);

        if (!data.success || auth == null || !validToken) {
          return ApiFailure<UserModel>(
            Failure(type: FailureType.server, serverMessage: data.message),
          );
        }

        try {
          await _storage.saveSession(
            token: auth.token,
            refreshToken: auth.refreshToken,
            userJson: jsonEncode(auth.user.toJson()),
            isOriginalAdmin: auth.user.role == ApiRoles.admin,
          );
        } catch (error) {
          if (kDebugMode) debugPrint('Session save failed: $error');
          return const ApiFailure<UserModel>(
            Failure(type: FailureType.storage),
          );
        }
        return ApiSuccess<UserModel>(auth.user);
    }
  }
}
