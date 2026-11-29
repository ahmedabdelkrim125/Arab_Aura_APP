import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_caller.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/utils/jwt_utils.dart';
import '../api/auth_api.dart';
import '../models/auth_requests.dart';
import '../models/auth_response.dart';
import '../models/user_model.dart';
import 'auth_repo.dart';

class AuthRepoImpl implements AuthRepo {
  AuthRepoImpl(this._api, this._caller, this._storage);

  final AuthApi _api;
  final ApiCaller _caller;
  final SecureStorageService _storage;

  String _normalizeEmail(String email) => email.trim().toLowerCase();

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
        LoginRequest(email: _normalizeEmail(email), password: password),
      ),
    );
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
          password: password,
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
    final result = await getProfile();
    final user = result.fold<UserModel?>((_) => null, (user) => user);
    if (user == null) return null;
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
    return user;
  }

  @override
  Future<void> logout() => _storage.clearSession();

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
            userJson: jsonEncode(auth.user.toJson()),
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
