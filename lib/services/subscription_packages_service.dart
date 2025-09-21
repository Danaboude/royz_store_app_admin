import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/subscription_package.dart';

class SubscriptionPackagesService {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.royzstore.com',
      headers: {'Content-Type': 'application/json'},
    ),
  );

  static Future<List<SubscriptionPackage>> getSubscriptionPackages() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get('/subscriptions/packages', options: Options(headers: {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    }));
        final data = response.data ?? response.data ?? [];
        return (data as List).map((e) => SubscriptionPackage.fromJson(e)).toList();
  }

  static Future<SubscriptionPackage> createSubscriptionPackage(Map<String, dynamic> pkg) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.post('/subscriptions/packages', data: pkg, options: Options(headers: {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    }));
    return SubscriptionPackage.fromJson(response.data['data'] ?? response.data);
  }

  static Future<SubscriptionPackage> updateSubscriptionPackage(int id, Map<String, dynamic> pkg) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.put('/subscriptions/packages/$id', data: pkg, options: Options(headers: {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    }));
    return SubscriptionPackage.fromJson(response.data['data'] ?? response.data);
  }

  static Future<void> deleteSubscriptionPackage(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.delete('/subscriptions/packages/$id', options: Options(headers: {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    }));
  }

  static Future<List<Map<String, dynamic>>> getVendorTypes() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get('/subscriptions/vendor-types', options: Options(headers: {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    }));
    return List<Map<String, dynamic>>.from(response.data['data'] ?? response.data ?? []);
  }
} 