import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

class AdminService {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.royzstore.com', // TODO: Make configurable
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  // Dashboard
  static Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.get(
        '/statistics/dashboard-summary',
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data['data'] ?? {};
    } catch (e) {
      throw Exception('Failed to load dashboard stats: $e');
    }
  }

  static Future<Map<String, dynamic>> getDashboardSummary() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.get(
        '/statistics/dashboard-summary',
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data['data'] ?? {};
    } catch (e) {
      throw Exception('Failed to load dashboard summary: $e');
    }
  }
  // Users
static Future<List<dynamic>> getAdminvendors() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');

  final response = await _dio.get(
    '/users/vendors/all-types',

    options: Options(
      headers: {
        if (token != null && token.isNotEmpty)
          'Authorization': 'Bearer $token',
      },
    ),
  );

  print(response.data.toString());

  // Check if response.data is a List
  if (response.data is List) {
    return response.data as List<dynamic>;
  } else if (response.data is Map && response.data['users'] != null) {
    // If backend wraps the list inside a 'users' field
    return response.data['users'] as List<dynamic>;
  } else {
    // Fallback
    return [];
  }
}

  // Users
  static Future<Map<String, dynamic>> getAdminUsers({
    int page = 1,
    int limit = 20,
    String search = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/users',
      queryParameters: {
        'page': page,
        'limit': limit,
        if (search.isNotEmpty) 'search': search,
      },
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    print('getAdminUsers response: ' + response.data.toString());
    // Backend returns { users: [...], total: N }
    return {
      'users': response.data['users'] ?? [],
      'total': response.data['total'] ?? (response.data['users']?.length ?? 0),
    };
  }

  static Future<void> updateUser(int userId, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.put(
      '/users/$userId',
      data: data,
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  static Future<void> deleteUser(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.delete(
      '/users/$userId',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  // Products
  static Future<Map<String, dynamic>> getAdminProducts({
    int page = 1,
    int limit = 20,
    String search = '',
    bool deleted = false,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.get(
        '/products',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (search.isNotEmpty) 'search': search,
          'deleted': deleted ? 1 : 0,
        },
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      //  final products = productsJson.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
      return {
        'products': response.data['products'],
        'total': response.data['total'] ?? response.data['products'].length,
      };
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  static Future<Map<String, dynamic>> createProduct(
    Map<String, dynamic> product,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.post(
        '/products',
        data: product,
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data['data'] ?? {};
    } catch (e) {
      throw Exception('Failed to create product: $e');
    }
  }

  static Future<Map<String, dynamic>> updateProduct(
    int id,
    Map<String, dynamic> product,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.put(
        '/products/$id',
        data: product,
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data['data'] ?? {};
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }

  static Future<void> deleteProduct(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      await _dio.delete(
        '/products/$id',
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }

  static Future<void> restoreProduct(int id) async {
    try {
      print('AdminService: Attempting to restore product with ID: $id');
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      print(
        'AdminService: Token available: ${token != null && token.isNotEmpty}',
      );

      // Use PATCH method to update only the deleted field
      final response = await _dio.patch(
        '/products/$id',
        data: {'deleted': 0},
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );

      print('AdminService: Restore response status: ${response.statusCode}');
      print('AdminService: Restore response data: ${response.data}');

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(
          'Failed to restore product: HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      print('AdminService: Error restoring product: $e');

      // Try alternative approach with PUT method
      try {
        print('AdminService: Trying PUT method as fallback...');
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('token');

        final updateResponse = await _dio.put(
          '/products/$id',
          data: {'deleted': 0},
          options: Options(
            headers: {
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
          ),
        );

        print(
          'AdminService: PUT restore response status: ${updateResponse.statusCode}',
        );
        print(
          'AdminService: PUT restore response data: ${updateResponse.data}',
        );

        if (updateResponse.statusCode != 200 &&
            updateResponse.statusCode != 201) {
          throw Exception(
            'Failed to restore product: HTTP ${updateResponse.statusCode}',
          );
        }
      } catch (putError) {
        print('AdminService: PUT method also failed: $putError');
        throw Exception('Failed to restore product: $e');
      }
    }
  }

  static Future<dynamic> exportProductsToExcel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.get(
        '/products/export/excel',
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
          responseType: ResponseType.bytes,
        ),
      );
      print('exportProductsToExcel response: ' + response.data.toString());

      return response.data;
    } catch (e) {
      throw Exception('Failed to export products: $e');
    }
  }

  // Orders
  static Future<Map<String, dynamic>> getAdminOrders({
    int page = 1,
    int limit = 20,
    String search = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/orders',
      queryParameters: {
        'page': page,
        'limit': limit,
        if (search.isNotEmpty) 'search': search,
      },
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    print('getAdminOrders response: ' + response.data.toString());
    // Backend returns { data: [...], total: N, ... }
    return {
      'orders': response.data['data'] ?? [],
      'total': response.data['total'] ?? (response.data['data']?.length ?? 0),
      'page': response.data['page'] ?? 1,
      'pageSize': response.data['pageSize'] ?? limit,
      'totalPages': response.data['totalPages'] ?? 1,
    };
  }

  static Future<Map<String, dynamic>> getAdminOrderById(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/orders/$id',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    return response.data['data'] ?? response.data;
  }

  static Future<void> updateOrderStatus(int orderId, String status) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.put(
      '/orders/$orderId/status',
      data: {'status': status},
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  static Future<void> updateOrderDetails(int orderId, Map<String, dynamic> orderData) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.put(
      '/orders/$orderId',
      data: orderData,
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  static Future<List<Map<String, dynamic>>> getDeliveryZones() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/delivery/zones',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  static Future<List<int>> exportOrdersToExcel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.get(
        '/orders/export/excel',
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
          responseType: ResponseType.bytes,
        ),
      );
      print('exportOrdersToExcel response: ' + response.data.toString());
      return List<int>.from(response.data);
    } catch (e) {
      print('exportOrdersToExcel error: $e');
      throw Exception('Failed to export orders: $e');
    }
  }

  // Sales by Month
  static Future<List<Map<String, dynamic>>> getSalesByMonth() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final year = DateTime.now().year;
      final response = await _dio.get(
        '/statistics/sales-by-month',
        queryParameters: {'year': year},
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      // Assuming response.data['data'] is a List<Map<String, dynamic>>
      return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
    } catch (e) {
      throw Exception('Failed to load sales by month: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getTopSellingProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.get(
        '/statistics/top-selling-products',
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
    } catch (e) {
      throw Exception('Failed to load top selling products: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getRevenueAnalytics() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.get(
        '/statistics/revenue-analytics',
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );

      return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
    } catch (e) {
      throw Exception('Failed to load revenue analytics: $e');
    }
  }

  // Admin Login (now uses /api/auth/signin and checks for admin role)
  static Future<String> adminLogin({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/signin',
        data: {'email': email, 'password': password},
      );
      final data = response.data;
  
      if (data['user'] != null &&
          (data['user']['roleId'] == 1 || data['user']['role_id'] == 1)) {
        if (data['token'] != null) {
          return data['token'];
        } else {
          throw Exception('Invalid login response: No token');
        }
      } else {
        throw Exception('Access denied: Not an admin');
      }
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  // Admin Login with user data (returns both token and user)
  static Future<Map<String, dynamic>> adminLoginWithUser({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/signin',
        data: {'email': email, 'password': password},
      );
      final data = response.data;
      print('LOGIN RESPONSE: ' + data.toString()); // Debug print
      final user = data['user'];
      final roleId =
          user?['roleId'] ??
          user?['role_id'] ??
          data['roleId'] ??
          data['role_id'];
      final isAdmin =
          (roleId == 1) || (user?['role']?.toString().toLowerCase() == 'admin');
      if (user != null && isAdmin) {
        if (data['token'] != null) {
          return {'token': data['token'], 'user': user};
        } else {
          throw Exception('Invalid login response: No token');
        }
      } else {
        print('Access denied: user object = ' + user.toString());
        throw Exception('Access denied: Not an admin');
      }
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  // Validate token and check admin role
  static Future<bool> validateToken(String token) async {
    try {
      final response = await _dio.get(
        '/statistics/dashboard-summary',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      // Assume user info is in response.data['user']
      final user = response.data['user'];
      if (user != null && user['role_id'] == 1) {
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // --- Media Upload ---
  static Future<String> uploadImage(File imageFile) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final formData = FormData.fromMap({
      'media': await MultipartFile.fromFile(
        imageFile.path,
        filename: imageFile.path.split('/').last,
      ),
    });
    final response = await _dio.post(
      '/product-media/upload',
      data: formData,
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
          'Content-Type': 'multipart/form-data',
        },
      ),
    );
    print(response.data);

    // Assume response.data['data'][0]['url']
    return response.data['data'][0]['url'];
  }

  static Future<String> uploadVideo(File videoFile) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final formData = FormData.fromMap({
      'media': await MultipartFile.fromFile(
        videoFile.path,
        filename: videoFile.path.split('/').last,
      ),
    });
    final response = await _dio.post(
      '/product-media/upload',
      data: formData,
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
          'Content-Type': 'multipart/form-data',
        },
      ),
    );
    print(response.data);

    // Assume response.data['data'][0]['url']
    return response.data['data'][0]['url'];
  }

  // --- Media Management ---
  static Future<List<Map<String, dynamic>>> getProductMedia(
    int productId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.get(
        '/product-media/products/$productId/media',
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      print('getProductMedia response: ${response.data}');
      // Return the media array from the response
      return List<Map<String, dynamic>>.from(
        response.data['data'] ?? response.data ?? [],
      );
    } catch (e) {
      print('Error getting product media: $e');
      return [];
    }
  }

  static Future<bool> deleteProductMedia(int mediaId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.delete(
        '/product-media/media/$mediaId',
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      print('deleteProductMedia response: ${response.data}');
      return response.data['success'] ?? true;
    } catch (e) {
      print('Error deleting product media: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>> updateProductWithMedia(
    int productId,
    Map<String, dynamic> productData,
    Map<String, dynamic> mediaData,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.put(
        '/products/$productId/with-media',
        data: {...productData, 'media': mediaData},
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      print('updateProductWithMedia response: ${response.data}');
      return response.data;
    } catch (e) {
      print('Error updating product with media: $e');
      rethrow;
    }
  }

  // Import products from Excel
  static Future<Map<String, dynamic>> importProductsFromExcel(
    List<int> fileBytes,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(fileBytes, filename: 'products.xlsx'),
    });
    final response = await _dio.post(
      '/products/import/excel',
      data: formData,
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
          'Content-Type': 'multipart/form-data',
        },
      ),
    );
    print('importProductsFromExcel response: ' + response.data.toString());
    return response.data;
  }

  // Banners
  static Future<List<dynamic>> getAdminBanners() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/banners',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    print(response.data);
    return response.data ?? response.data ?? [];
  }

  static Future<Map<String, dynamic>> createBanner(
    Map<String, dynamic> banner,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.post(
      '/banners',
      data: banner,
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    return response.data['data'] ?? response.data;
  }

  static Future<Map<String, dynamic>> updateBanner(
    int id,
    Map<String, dynamic> banner,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.put(
      '/banners/$id',
      data: banner,
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    return response.data['data'] ?? response.data;
  }

  static Future<void> deleteBanner(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.delete(
      '/banners/$id',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  static Future<String> uploadBannerImage(File imageFile) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final formData = FormData.fromMap({
      'banner_image': await MultipartFile.fromFile(
        imageFile.path,
        filename: imageFile.path.split('/').last,
      ),
    });
    final response = await _dio.post(
      '/banners/upload',
      data: formData,
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
          'Content-Type': 'multipart/form-data',
        },
      ),
    );
    return response.data['url'] ?? response.data['data']?[0]?['url'];
  }

  // Categories
  static Future<List<dynamic>> getAdminCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/categories',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    return response.data['data'] ?? response.data ?? [];
  }

  // Coupons
  static Future<List<dynamic>> getAdminCoupons() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/coupons',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    print('Coupons API response: ${response.data}');
    return response.data ?? [];
  }

  static Future<Map<String, dynamic>> createCoupon(
    Map<String, dynamic> coupon,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.post(
      '/coupons',
      data: coupon,
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    return response.data['data'] ?? response.data;
  }

  static Future<Map<String, dynamic>> updateCoupon(
    int id,
    Map<String, dynamic> coupon,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.put(
      '/coupons/$id',
      data: coupon,
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    return response.data['data'] ?? response.data;
  }

  static Future<void> deleteCoupon(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.delete(
      '/coupons/$id',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  // Reviews
  static Future<Map<String, dynamic>> getAdminReviews({
    int page = 1,
    int limit = 20,
    String search = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/reviews',
      queryParameters: {
        'page': page,
        'limit': limit,
        if (search.isNotEmpty) 'search': search,
      },
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    print(response.data);
    return response.data;
  }

  static Future<void> updateAdminReview(
    int id,
    Map<String, dynamic> data,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.put(
      '/reviews/$id',
      data: data,
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  static Future<void> deleteAdminReview(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.delete(
      '/reviews/$id',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  static Future<List<dynamic>> exportReviewsToExcel({
    String search = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/reviews/export/excel',
      queryParameters: {if (search.isNotEmpty) 'search': search},
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
        responseType: ResponseType.bytes,
      ),
    );
    return response.data;
  }

  // Subscription Packages
  static Future<List<dynamic>> getSubscriptionPackages() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/subscriptions/packages',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    return response.data['data'] ?? response.data ?? [];
  }

  static Future<void> deleteSubscriptionPackage(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.delete(
      '/subscriptions/packages/$id',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  // Site Settings (for phone numbers, etc.)
  static Future<Map<String, dynamic>> getSiteSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/static-pages/site-settings',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    return response.data;
  }

  static Future<void> updateSiteSetting(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.post(
      '/static-pages/site-settings',
      data: {key: value},
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  // Vendor Analytics
  static Future<List<dynamic>> getSalesBySeller({
    int? vendorId,
    String? startDate,
    String? endDate,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/statistics/sales-by-seller',
      queryParameters: {
        if (vendorId != null) 'vendorId': vendorId,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      },
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    return response.data;
  }

  // Vendor Analytics (comprehensive)
  static Future<Map<String, dynamic>> getVendorAnalytics() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/statistics/vendor-analytics',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    return response.data['data'] ?? response.data ?? {};
  }

  // Vendor Monitoring Stats
  static Future<Map<String, dynamic>> getVendorMonitoringStats({
    int page = 1,
    int limit = 20,
    String search = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/statistics/vendor-monitoring',
      queryParameters: {
        'page': page,
        'limit': limit,
        if (search.isNotEmpty) 'search': search,
      },
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    return response.data;
  }

  // Vendor Notifications
  static Future<List<dynamic>> getVendorNotifications({int? vendorId}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/notifications',
      queryParameters: {if (vendorId != null) 'vendorId': vendorId},
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    print(response.data);
    return response.data;
  }

  static Future<void> markNotificationAsRead(int notificationId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.post(
      '/notifications/mark-read',
      data: {'notificationId': notificationId},
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  // Subscription Assignment
  static Future<void> assignSubscriptionToVendor(
    Map<String, dynamic> payload,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.post(
      '/subscriptions/assign-subscription',
      data: payload,
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  // Role Management
  static Future<List<dynamic>> getRoles() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await _dio.get(
      '/roles',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
    return response.data;
  }

  static Future<void> assignRoleToUser(int userId, int roleId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    await _dio.post(
      '/users/assign-role',
      data: {'userId': userId, 'roleId': roleId},
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  // ============================================================================
  // NOTIFICATION API FUNCTIONS
  // ============================================================================

  // Get notification statistics
  static Future<Map<String, dynamic>> getNotificationStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.get(
        '/notifications/stats',
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      print(response.data);

      return response.data['data'] ?? {};
    } catch (e) {
      throw Exception('Failed to load notification stats: $e');
    }
  }

  // Get FCM token statistics
  static Future<Map<String, dynamic>> getFCMTokenStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.get(
        '/notifications/fcm-stats',
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      print(response.data);

      return response.data['data'] ?? {};
    } catch (e) {
      throw Exception('Failed to load FCM token stats: $e');
    }
  }

  // Send notification to specific user
  static Future<Map<String, dynamic>> sendNotificationToUser(
    Map<String, dynamic> payload,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.post(
        '/notifications/send-to-user',
        data: payload,
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      print(response.data);

      return response.data;
    } catch (e) {
      throw Exception('Failed to send notification to user: $e');
    }
  }

  // Send notification to users by role
  static Future<Map<String, dynamic>> sendNotificationToRole(
    Map<String, dynamic> payload,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.post(
        '/notifications/send-to-role',
        data: payload,
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      print(response.data);

      return response.data;
    } catch (e) {
      throw Exception('Failed to send notification to role: $e');
    }
  }

  // Send notification to all vendors
  static Future<Map<String, dynamic>> sendNotificationToVendors(
    Map<String, dynamic> payload,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.post(
        '/notifications/send-to-vendors',
        data: payload,
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      print(response.data);

      return response.data;
    } catch (e) {
      print(e);
      throw Exception('Failed to send notification to vendors: $e');
    }
  }

  // Send notification to all customers
  static Future<Map<String, dynamic>> sendNotificationToCustomers(
    Map<String, dynamic> payload,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.post(
        '/notifications/send-to-customers',
        data: payload,
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      print(response.data);

      return response.data;
    } catch (e) {
      throw Exception('Failed to send notification to customers: $e');
    }
  }

  // Send notification to all users
  static Future<Map<String, dynamic>> sendNotificationToAllUsers(
    Map<String, dynamic> payload,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.post(
        '/notifications/send-to-all',
        data: payload,
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      print(response.data);

      return response.data;
    } catch (e) {
      throw Exception('Failed to send notification to all users: $e');
    }
  }

  // Download Excel template for product import
  static Future<List<int>> downloadExcelTemplate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await _dio.get(
        '/products/import/template',
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
          responseType: ResponseType.bytes,
        ),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to download Excel template: $e');
    }
  }
}
