import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:ecommerce_mobile_royz_admin/models/product.dart';
import 'package:equatable/equatable.dart';
import '../services/admin_service.dart';

part 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit() : super(ProductsLoading());

  int _currentPage = 1;
  int _limit = 20;
  String _search = '';
  bool _showDeleted = false;

  void loadProducts({int? page, String? search, bool? showDeleted}) async {
    emit(ProductsLoading());
    try {
      _currentPage = page ?? _currentPage;
      _search = search ?? _search;
      _showDeleted = showDeleted ?? _showDeleted;
      final data = await AdminService.getAdminProducts(
        page: _currentPage,
        limit: _limit,
        search: _search,
        deleted: _showDeleted,
      );
final List<Product> products = (data['products'] as List)
    .map((e) => Product.fromJson(e as Map<String, dynamic>))
    .toList();
final total = data['total'] ?? 0;
      emit(ProductsLoaded(
        products: products,
        total: total,
        currentPage: _currentPage,
        totalPages: (total / _limit).ceil(),
        showDeleted: _showDeleted,
        search: _search,
      ));
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  void searchProducts(String search) {
    _search = search;
    loadProducts(page: 1, search: search);
  }

  void toggleShowDeleted() {
    _showDeleted = !_showDeleted;
    loadProducts(page: 1, showDeleted: _showDeleted);
  }

  Future<void> deleteProduct(int id) async {
    try {
      await AdminService.deleteProduct(id);
      loadProducts();
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> restoreProduct(int id) async {
    try {
            await AdminService.restoreProduct(id);
            loadProducts();
    } catch (e) {
            emit(ProductsError(e.toString()));
    }
  }

  Future<void> createProduct(Map<String, dynamic> product) async {
    try {
      await AdminService.createProduct(product);
      loadProducts();
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> updateProduct(int id, Map<String, dynamic> product) async {
    try {
      await AdminService.updateProduct(id, product);
      loadProducts();
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> importProductsFromExcel(List<int> fileBytes) async {
    emit(ProductsLoading());
    try {
      await AdminService.importProductsFromExcel(fileBytes);
      loadProducts();
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<List<int>?> exportProductsToExcel() async {
    emit(ProductsLoading());
    try {
      final bytes = await AdminService.exportProductsToExcel();
      return bytes;
    } catch (e) {
      emit(ProductsError(e.toString()));
      return null;
    }
  }

  // Example: handle image/video file upload (to be extended as needed)
  Future<String?> uploadImage(File imageFile) async {
    emit(ProductsLoading());
    try {
      final url = await AdminService.uploadImage(imageFile);
      return url;
    } catch (e) {
      emit(ProductsError(e.toString()));
      return null;
    }
  }

  Future<String?> uploadVideo(File videoFile) async {
    emit(ProductsLoading());
    try {
      final url = await AdminService.uploadVideo(videoFile);
      return url;
    } catch (e) {
      emit(ProductsError(e.toString()));
      return null;
    }
  }

  void goToPage(int page) {
    loadProducts(page: page);
  }
}
