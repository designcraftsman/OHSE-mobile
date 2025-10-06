class AdminDashboardData {
  final int totalUsers;
  final int activeUsers;
  final int totalRoles;
  final int recentLogins;

  AdminDashboardData({
    required this.totalUsers,
    required this.activeUsers,
    required this.totalRoles,
    required this.recentLogins,
  });

  factory AdminDashboardData.fromJson(Map<String, dynamic> json) {
    return AdminDashboardData(
      totalUsers: json['totalUsers'] ?? 0,
      activeUsers: json['activeUsers'] ?? 0,
      totalRoles: json['totalRoles'] ?? 0,
      recentLogins: json['recentLogins'] ?? 0,
    );
  }
}
