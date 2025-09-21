import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/category.dart';

class CategoriesService {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://192.168.1.23:5000',
      headers: {'Content-Type': 'application/json'},
    ),
  );

  static Future<List<Category>> getCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get('/categories', options: Options(headers: {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    }));
    final data = response.data['data'] ?? response.data ?? [];
    return (data as List).map((e) => Category.fromJson(e)).toList();
  }

  static Future<void> createCategory(Map<String, dynamic> category) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.post('/categories', data: category, options: Options(headers: {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    }));
    final data = response.data['data'] ?? response.data;
    if (data is Map<String, dynamic> && data.containsKey('category_id') && data.containsKey('name_en')) {
      Category.fromJson(data); // Optionally use or return this if needed
    }
    // else: just a message, do nothing
  }

  static Future<void> updateCategory(int id, Map<String, dynamic> category) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.put('/categories/$id', data: category, options: Options(headers: {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    }));
    final data = response.data['data'] ?? response.data;
    if (data is Map<String, dynamic> && data.containsKey('category_id') && data.containsKey('name_en')) {
      Category.fromJson(data); // Optionally use or return this if needed
    }
    // else: just a message, do nothing
  }

  static Future<void> deleteCategory(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.delete('/categories/$id', options: Options(headers: {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    }));
  }

  static Future<void> reorderCategories(List<int> order) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.put('/categories/order', data: {'order': order}, options: Options(headers: {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    }));
  }
} 