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
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: ((json['id'] ?? json['_id']) as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      username: (json['username'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      role: (json['role'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      walletBalance: (json['walletBalance'] as num?) ?? 0,
      profileCompleted: json['profileCompleted'] == true,
    );
  }

  final String id;
  final String name;
  final String username;
  final String email;
  final String role;
  final String phone;
  final num walletBalance;
  final bool profileCompleted;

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
    };
  }
}
