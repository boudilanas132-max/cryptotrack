class AdminUserModel {
  final int id;
  final String fullName;
  final String email;
  final String role;
  final bool enabled;
  final String preferredCurrency;
  final int portfoliosCount;
  final DateTime? createdAt;

  const AdminUserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.enabled,
    required this.preferredCurrency,
    required this.portfoliosCount,
    this.createdAt,
  });

  factory AdminUserModel.fromJson(Map<String, dynamic> json) {
    return AdminUserModel(
      id: (json['id'] as num).toInt(),
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'USER',
      enabled: json['enabled'] as bool? ?? true,
      preferredCurrency: json['preferredCurrency'] as String? ?? 'USD',
      portfoliosCount: (json['portfoliosCount'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }
}

class AdminStatsModel {
  final int totalUsers;
  final int activeUsers;
  final int totalPortfolios;
  final int totalTransactions;
  final double totalSimulatedVolume;
  final int totalCryptos;
  final int activeCryptos;

  const AdminStatsModel({
    required this.totalUsers,
    required this.activeUsers,
    required this.totalPortfolios,
    required this.totalTransactions,
    required this.totalSimulatedVolume,
    required this.totalCryptos,
    required this.activeCryptos,
  });

  factory AdminStatsModel.fromJson(Map<String, dynamic> json) {
    return AdminStatsModel(
      totalUsers: (json['totalUsers'] as num?)?.toInt() ?? 0,
      activeUsers: (json['activeUsers'] as num?)?.toInt() ?? 0,
      totalPortfolios: (json['totalPortfolios'] as num?)?.toInt() ?? 0,
      totalTransactions: (json['totalTransactions'] as num?)?.toInt() ?? 0,
      totalSimulatedVolume: (json['totalSimulatedVolume'] as num?)?.toDouble() ?? 0,
      totalCryptos: (json['totalCryptos'] as num?)?.toInt() ?? 0,
      activeCryptos: (json['activeCryptos'] as num?)?.toInt() ?? 0,
    );
  }
}
