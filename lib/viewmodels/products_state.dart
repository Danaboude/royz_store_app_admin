part of 'products_cubit.dart';

abstract class ProductsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProductsLoading extends ProductsState {}


class ProductsLoaded extends ProductsState {
  final List<Product> products;
  final int total;
  final int currentPage;
  final int totalPages;
  final bool showDeleted;
  final String search;

  ProductsLoaded({
    required this.products,
    required this.total,
    required this.currentPage,
    required this.totalPages,
    required this.showDeleted,
    required this.search,
  });

  @override
  List<Object?> get props => [products, total, currentPage, totalPages, showDeleted, search];
}

class ProductsError extends ProductsState {
  final String message;
  ProductsError(this.message);
  @override
  List<Object?> get props => [message];
}
