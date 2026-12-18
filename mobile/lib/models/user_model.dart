class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String role;
  final bool enabled;
  final String? avatarUrl;
  final String preferredCurrency;
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.enabled,
    this.avatarUrl,
    required this.preferredCurrency,
    this.createdAt,
  });

  bool get isAdmin => role.toUpperCase() == 'ADMIN';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num).toInt(),
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'USER',
      enabled: json['enabled'] as bool? ?? true,
      avatarUrl: json['avatarUrl'] as String?,
      preferredCurrency: json['preferredCurrency'] as String? ?? 'USD',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }
}
