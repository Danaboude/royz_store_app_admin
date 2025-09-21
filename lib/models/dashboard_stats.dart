class DashboardStats {
  final int totalUsers;
  final int totalOrders;
  final double totalRevenue;
  final int activeVendors;

  DashboardStats({
    required this.totalUsers,
    required this.totalOrders,
    required this.totalRevenue,
    required this.activeVendors,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalUsers: json['totalUsers'] ?? 0,
      totalOrders: json['totalOrders'] ?? 0,
      totalRevenue: (json['totalRevenue'] ?? 0).toDouble(),
      activeVendors: json['activeVendors'] ?? 0,
    );
  }
} 