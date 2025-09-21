import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/admin_service.dart';
import '../models/dashboard_stats.dart';
import 'package:easy_localization/easy_localization.dart';

// Dashboard State
abstract class DashboardState {}

class DashboardInitial extends DashboardState {}
class DashboardLoading extends DashboardState {}
class DashboardLoaded extends DashboardState {
  final DashboardStats stats;
  final double todayRevenue;
  final double monthRevenue;
  final int totalCustomers;
  final int totalProducts;
  final int outOfStockProducts;
  final int pendingOrders;
  final double averageOrderValue;
  DashboardLoaded({
    required this.stats,
    required this.todayRevenue,
    required this.monthRevenue,
    required this.totalCustomers,
    required this.totalProducts,
    required this.outOfStockProducts,
    required this.pendingOrders,
    required this.averageOrderValue,
  });
}
class DashboardError extends DashboardState {
  final String message;
  DashboardError(this.message);
}

/// Helper to warn if a localization key is missing.
String trWarn(String key) {
  final value = key.tr();
  if (value == key) {
    // This means the key is missing in the current locale
    // You can also return '[MISSING: $key]' to show in UI
    // return '[MISSING: $key]';
    // For now, just print a warning:
    // ignore: avoid_print
      }
  return value;
}

// Example usage:
// Text(trWarn('dashboard.title'));

// Dashboard Cubit
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit() : super(DashboardInitial());

  double parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  int parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }

  Future<void> loadDashboardStats() async {
    emit(DashboardLoading());
    try {
      final data = await AdminService.getDashboardSummary();
      final stats = DashboardStats(
        totalUsers: parseInt(data['total_users']),
        totalOrders: parseInt(data['total_orders']),
        totalRevenue: parseDouble(data['total_revenue']),
        activeVendors: parseInt(data['active_vendors']),
      );
      emit(DashboardLoaded(
        stats: stats,
        todayRevenue: parseDouble(data['today_revenue']),
        monthRevenue: parseDouble(data['month_revenue']),
        totalCustomers: parseInt(data['total_customers']),
        totalProducts: parseInt(data['total_products']),
        outOfStockProducts: parseInt(data['out_of_stock_products']),
        pendingOrders: parseInt(data['pending_orders']),
        averageOrderValue: parseDouble(data['average_order_value']),
      ));
    } catch (e) {
            emit(DashboardError(e.toString()));
    }
  }

  Future<List<Map<String, dynamic>>> loadSalesByMonth() async {
    try {
      final data = await AdminService.getSalesByMonth();
      // Assuming data is a list of maps with keys 'month' and 'sales'
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
            return [];
    }
  }
}

