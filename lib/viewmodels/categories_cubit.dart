import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/category.dart';
import '../services/categories_service.dart';

part 'categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit() : super(CategoriesInitial());

  Future<void> loadCategories() async {
    emit(CategoriesLoading());
    try {
      final categories = await CategoriesService.getCategories();
      emit(CategoriesLoaded(categories));
    } catch (e) {
      emit(CategoriesError(e.toString()));
    }
  }

  Future<void> addCategory(Map<String, dynamic> category) async {
    try {
      await CategoriesService.createCategory(category);
      await loadCategories();
    } catch (e) {
      emit(CategoriesError(e.toString()));
    }
  }

  Future<void> updateCategory(int id, Map<String, dynamic> category) async {
    try {
      await CategoriesService.updateCategory(id, category);
      await loadCategories();
    } catch (e) {
      emit(CategoriesError(e.toString()));
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await CategoriesService.deleteCategory(id);
      await loadCategories();
    } catch (e) {
      emit(CategoriesError(e.toString()));
    }
  }

  Future<void> reorderCategories(List<int> order) async {
    try {
      await CategoriesService.reorderCategories(order);
      await loadCategories();
    } catch (e) {
      emit(CategoriesError(e.toString()));
    }
  }
}