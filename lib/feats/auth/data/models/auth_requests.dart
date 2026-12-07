class RegisterRequest {
  const RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.role,
    this.nationalId,
    this.brandName,
  });

  final String name;
  final String email;
  final String password;
  final String phone;
  final String role;
  final String? nationalId;
  final String? brandName;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
      'role': role,
      if (nationalId != null) 'nationalId': nationalId,
      if (brandName != null) 'brandName': brandName,
    };
  }
}

class LoginRequest {
  const LoginRequest({
    required this.email,
    required this.password,
    this.deviceToken,
    this.deviceType,
  });

  final String email;
  final String password;

  /// FCM token (optional). The collection sends it on login so the backend can
  /// register the device in one round-trip.
  final String? deviceToken;
  final String? deviceType;

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      if (deviceToken != null && deviceToken!.isNotEmpty)
        'deviceToken': deviceToken,
      if (deviceType != null) 'deviceType': deviceType,
    };
  }
}

class DeviceTokenRequest {
  const DeviceTokenRequest({
    required this.deviceToken,
    required this.deviceType,
  });

  final String deviceToken;
  final String deviceType;

  Map<String, dynamic> toJson() {
    return {'deviceToken': deviceToken, 'deviceType': deviceType};
  }
}
