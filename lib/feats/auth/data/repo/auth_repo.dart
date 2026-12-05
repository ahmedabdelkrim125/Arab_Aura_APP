import '../../../../core/network/api_result.dart';
import '../models/user_model.dart';

abstract interface class AuthRepo {
  Future<ApiResult<UserModel>> login({
    required String email,
    required String password,
  });

  Future<ApiResult<UserModel>> googleLogin({
    required String email,
    required String name,
    String role = 'customer',
  });

  Future<ApiResult<UserModel>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
    String? nationalId,
    String? brandName,
  });

  Future<ApiResult<String>> forgotPassword({
    required String identifier,
    required String method,
  });

  Future<ApiResult<String>> verifyOtp({
    required String identifier,
    required String otpCode,
  });

  Future<ApiResult<String>> resetPassword({
    required String identifier,
    required String otpCode,
    required String newPassword,
  });

  Future<ApiResult<UserModel>> updateProfile({
    String? name,
    String? phone,
    String? avatar,
    String? newPassword,
    Map<String, String>? socialLinks,
  });

  Future<ApiResult<void>> registerDeviceToken({
    required String deviceToken,
    required String deviceType,
  });

  Future<ApiResult<UserModel>> getProfile();

  Future<bool> hasSession();

  Future<bool> isOriginalAdmin();

  Future<UserModel?> getSavedUser();

  /// Fetches the full profile from `/auth/me`, stores it as the saved user
  /// (the login response may omit fields like `phone`) and returns it.
  /// Returns null when offline / the request fails; the saved user stays as is.
  Future<UserModel?> refreshSavedUser();

  Future<void> logout();
}
