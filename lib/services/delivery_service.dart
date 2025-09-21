import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DeliveryService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://api.royzstore.com',
    headers: {'Content-Type': 'application/json'},
  ));

  static Future<Map<String, dynamic>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return token != null && token.isNotEmpty ? {'Authorization': 'Bearer $token'} : {};
  }

  static Future<List<Map<String, dynamic>>> getUnassignedOrders() async {
    final headers = await _authHeaders();
    final resp = await _dio.get('/delivery/orders/unassigned', options: Options(headers: headers));
    return List<Map<String, dynamic>>.from(resp.data['data'] ?? []);
  }

  static Future<List<Map<String, dynamic>>> getAvailableDeliveryPersonnel() async {
    final headers = await _authHeaders();
    final resp = await _dio.get('/delivery/personnel/available', options: Options(headers: headers));
    return List<Map<String, dynamic>>.from(resp.data['data'] ?? []);
  }

  static Future<void> assignOrderToDelivery(int orderId, int deliveryId, {String? notes}) async {
    final headers = await _authHeaders();
            await _dio.post('/delivery/orders/assign',
      data: {
        'order_id': orderId,
        'delivery_id': deliveryId,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
      options: Options(headers: headers),
    );
    
      }

  static Future<Map<String, dynamic>> getOrderTracking(int orderId) async {
    final headers = await _authHeaders();
    final resp = await _dio.get('/delivery/orders/$orderId/tracking', options: Options(headers: headers));
    return resp.data['data'] ?? {};
  }

  static Future<List<Map<String, dynamic>>> getDeliveryZones() async {
    final headers = await _authHeaders();
    final resp = await _dio.get('/delivery/zones', options: Options(headers: headers));
        return List<Map<String, dynamic>>.from(resp.data['data'] ?? []);
  }

  static Future<void> createDeliveryZone(Map<String, dynamic> zone) async {
    final headers = await _authHeaders();
    await _dio.post('/delivery/zones', data: zone, options: Options(headers: headers));
  }

  static Future<void> updateDeliveryZone(int zoneId, Map<String, dynamic> zone) async {
    final headers = await _authHeaders();
    await _dio.put('/delivery/zones/$zoneId', data: zone, options: Options(headers: headers));
  }

  static Future<void> deleteDeliveryZone(int zoneId) async {
    final headers = await _authHeaders();
    await _dio.delete('/delivery/zones/$zoneId', options: Options(headers: headers));
  }

  static Future<List<Map<String, dynamic>>> getDeliveryPersonnel() async {
    final headers = await _authHeaders();
    final resp = await _dio.get('/delivery/personnel', options: Options(headers: headers));
    return List<Map<String, dynamic>>.from(resp.data['data'] ?? resp.data ?? []);
  }

  static Future<Map<String, dynamic>> createDeliveryPersonnel(Map<String, dynamic> personnel) async {
    final headers = await _authHeaders();
    final resp = await _dio.post('/delivery/personnel', data: personnel, options: Options(headers: headers));
    return resp.data['data'] ?? resp.data;
  }

  static Future<Map<String, dynamic>> updateDeliveryPersonnel(int id, Map<String, dynamic> personnel) async {
    final headers = await _authHeaders();
    final resp = await _dio.put('/delivery/personnel/$id', data: personnel, options: Options(headers: headers));
    return resp.data['data'] ?? resp.data;
  }

  static Future<void> deleteDeliveryPersonnel(int id) async {
    final headers = await _authHeaders();
    await _dio.delete('/delivery/personnel/$id', options: Options(headers: headers));
  }

  static Future<Map<String, dynamic>> getDeliveryPersonnelEarnings(int id) async {
    final headers = await _authHeaders();
    final resp = await _dio.get('/delivery/personnel/$id/earnings', options: Options(headers: headers));
    return resp.data['data'] ?? resp.data;
  }
} 