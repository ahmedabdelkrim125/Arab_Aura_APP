class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.role,
    required this.phone,
    required this.walletBalance,
    required this.profileCompleted,
    this.avatar = '',
    this.brandName = '',
    this.nationalId = '',
    this.birthDate = '',
    this.googleId = '',
    this.deviceType = '',
    this.status = 'active',
    this.socialLinks = const <String, String>{},
    this.currentLat,
    this.currentLng,
    this.isOnline = false,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawLinks = json['socialLinks'];
    final links = <String, String>{};
    if (rawLinks is Map) {
      for (final entry in rawLinks.entries) {
        final v = entry.value?.toString() ?? '';
        if (v.isNotEmpty) links[entry.key.toString()] = v;
      }
    }
    return UserModel(
      id: ((json['id'] ?? json['_id']) as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      username: (json['username'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      role: ((json['role'] as String?) ?? '').toLowerCase(),
      phone: (json['phone'] as String?) ?? '',
      walletBalance: (json['walletBalance'] as num?) ?? 0,
      profileCompleted: json['profileCompleted'] == true,
      avatar: (json['avatar'] as String?) ?? '',
      brandName: (json['brandName'] as String?) ?? '',
      nationalId: (json['nationalId'] as String?) ?? '',
      birthDate: (json['birthDate'] as String?) ?? '',
      googleId: (json['googleId'] as String?) ?? '',
      deviceType: (json['deviceType'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'active',
      socialLinks: links,
      currentLat: (json['currentLat'] as num?)?.toDouble(),
      currentLng: (json['currentLng'] as num?)?.toDouble(),
      isOnline: json['isOnline'] == true,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  static DateTime? _parseDate(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw.trim());
  }

  final String id;
  final String name;
  final String username;
  final String email;
  final String role;
  final String phone;
  final num walletBalance;
  final bool profileCompleted;
  final String avatar;
  final String brandName;
  final String nationalId;
  final String birthDate;
  final String googleId;
  final String deviceType;
  final String status;
  final Map<String, String> socialLinks;
  final double? currentLat;
  final double? currentLng;
  final bool isOnline;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? '' : parts.first;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'role': role,
      'phone': phone,
      'walletBalance': walletBalance,
      'profileCompleted': profileCompleted,
      if (avatar.isNotEmpty) 'avatar': avatar,
      if (brandName.isNotEmpty) 'brandName': brandName,
      if (nationalId.isNotEmpty) 'nationalId': nationalId,
      if (birthDate.isNotEmpty) 'birthDate': birthDate,
      if (googleId.isNotEmpty) 'googleId': googleId,
      if (deviceType.isNotEmpty) 'deviceType': deviceType,
      'status': status,
      if (socialLinks.isNotEmpty) 'socialLinks': socialLinks,
      if (currentLat != null) 'currentLat': currentLat,
      if (currentLng != null) 'currentLng': currentLng,
      'isOnline': isOnline,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }
}
