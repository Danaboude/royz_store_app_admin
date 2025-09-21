import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/admin_service.dart';
import '../models/order.dart';

abstract class OrdersState {}
class OrdersLoading extends OrdersState {}
class OrdersLoaded extends OrdersState {
  final List<Order> orders;
  final int currentPage;
  final int totalPages;
  final String search;
  final bool exporting;
  OrdersLoaded({required this.orders, required this.currentPage, required this.totalPages, required this.search, this.exporting = false});
}
class OrdersError extends OrdersState {
  final String message;
  OrdersError(this.message);
}
class OrdersExporting extends OrdersState {}
class OrdersStatusUpdating extends OrdersState {}
class OrdersDetailsLoaded extends OrdersState {
  final Order order;
  OrdersDetailsLoaded(this.order);
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit() : super(OrdersLoading());
  int _currentPage = 1;
  int _limit = 20;
  String _search = '';
  int _totalPages = 1;

  Future<void> loadOrders({int? page, String? search}) async {
    emit(OrdersLoading());
    try {
      _currentPage = page ?? _currentPage;
      _search = search ?? _search;
      final data = await AdminService.getAdminOrders(page: _currentPage, limit: _limit, search: _search);
      final List<Order> orders = (data['orders'] as List).map((e) => Order.fromJson(e)).toList();
      final total = data['total'] ?? orders.length;
      _totalPages = (total / _limit).ceil();
      emit(OrdersLoaded(orders: orders, currentPage: _currentPage, totalPages: _totalPages, search: _search));
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }

  void searchOrders(String search) {
    _search = search;
    loadOrders(page: 1, search: search);
  }

  void goToPage(int page) {
    loadOrders(page: page);
  }

  Future<void> updateOrderStatus(int orderId, String status) async {
    emit(OrdersStatusUpdating());
    try {
      await AdminService.updateOrderStatus(orderId, status);
      loadOrders();
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }

  Future<List<int>?> exportOrders() async {
    emit(OrdersExporting());
    try {
      final bytes = await AdminService.exportOrdersToExcel();
      return bytes;
    } catch (e) {
      emit(OrdersError(e.toString()));
      return null;
    }
  }

  Future<void> fetchOrderDetails(int orderId) async {
    emit(OrdersLoading());
    try {
      final data = await AdminService.getAdminOrderById(orderId);
      final order = Order.fromJson(data);
      emit(OrdersDetailsLoaded(order));
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }
} 