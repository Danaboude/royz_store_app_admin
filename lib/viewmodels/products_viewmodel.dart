import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/admin_service.dart';

abstract class ProductsState {}
class ProductsInitial extends ProductsState {}
class ProductsLoading extends ProductsState {}
class ProductsLoaded extends ProductsState {
  final List<dynamic> products;
  ProductsLoaded(this.products);
}
class ProductsError extends ProductsState {
  final String message;
  ProductsError(this.message);
}

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit() : super(ProductsInitial());

  Future<void> loadProducts() async {
    emit(ProductsLoading());
    try {
      final products = await AdminService.getAdminProducts();
      emit(ProductsLoaded(products as List));
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }
} 