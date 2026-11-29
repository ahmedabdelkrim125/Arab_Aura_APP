import '../../../../core/network/api_result.dart';
import '../models/user_model.dart';

abstract interface class AuthRepo {
  Future<ApiResult<UserModel>> login({
    required String email,
    required String password,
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

  Future<ApiResult<void>> registerDeviceToken({
    required String deviceToken,
    required String deviceType,
  });

  Future<ApiResult<UserModel>> getProfile();

  Future<bool> hasSession();

  Future<UserModel?> getSavedUser();

  /// Fetches the full profile from `/auth/me`, stores it as the saved user
  /// (the login response may omit fields like `phone`) and returns it.
  /// Returns null when offline / the request fails; the saved user stays as is.
  Future<UserModel?> refreshSavedUser();

  Future<void> logout();
}
