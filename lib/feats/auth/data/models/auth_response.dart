import 'user_model.dart';

class AuthData {
  const AuthData({
    required this.token,
    this.refreshToken = '',
    required this.user,
  });

  factory AuthData.fromJson(Map<String, dynamic> json) {
    return AuthData(
      token: ((json['token'] ?? json['accessToken']) as String?) ?? '',
      refreshToken: (json['refreshToken'] as String?) ?? '',
      user: UserModel.fromJson(
        (json['user'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
      ),
    );
  }

  final String token;
  final String refreshToken;
  final UserModel user;
}

class AuthResponse {
  const AuthResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return AuthResponse(
      success: json['success'] == true,
      message: (json['message'] as String?) ?? '',
      data: data is Map<String, dynamic> ? AuthData.fromJson(data) : null,
    );
  }

  final bool success;
  final String message;
  final AuthData? data;
}

class UserResponse {
  const UserResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return UserResponse(
      success: json['success'] == true,
      message: (json['message'] as String?) ?? '',
      data: data is Map<String, dynamic> ? UserModel.fromJson(data) : null,
    );
  }

  final bool success;
  final String message;
  final UserModel? data;
}
