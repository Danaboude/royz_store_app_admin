import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/admin_service.dart';

abstract class OrdersState {}
class OrdersInitial extends OrdersState {}
class OrdersLoading extends OrdersState {}
class OrdersLoaded extends OrdersState {
  final List<dynamic> orders;
  OrdersLoaded(this.orders);
}
class OrdersError extends OrdersState {
  final String message;
  OrdersError(this.message);
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit() : super(OrdersInitial());

  Future<void> loadOrders() async {
    emit(OrdersLoading());
    try {
      final response = await AdminService.getAdminOrders();
      emit(OrdersLoaded(response['orders']));
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }
} 