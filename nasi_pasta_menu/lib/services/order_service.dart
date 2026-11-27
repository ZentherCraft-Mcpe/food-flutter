
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../utils/api_config.dart';
import 'auth_service.dart';

class OrderService {
  static Map<String, String> get _headers => AuthService.headers;

  static Future<Map<String, dynamic>> checkout({
    required String customerName,
    required String phone,
    required String address,
    String notes = '',
  }) async {
    final response = await http.post(
      Uri.parse(ApiConfig.checkout),
      headers: _headers,
      body: jsonEncode({
        'customer_name': customerName,
        'phone': phone,
        'delivery_address': address,
        'notes': notes,
        'payment_method': 'cod',
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(result['message'] ?? 'Checkout gagal');
    }

    dynamic order = result['order'] ?? result['data'] ?? result;

    if (order is! Map) {
      throw Exception('Data pesanan tidak ditemukan');
    }

    if (order['order'] is Map) {
      order = order['order'];
    }

    return Map<String, dynamic>.from(order);
  }

  static Future<List<Map<String, dynamic>>> getOrders() async {
    final response = await http.get(
      Uri.parse(ApiConfig.orders),
      headers: _headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil riwayat pesanan');
    }

    dynamic data = jsonDecode(response.body);

    if (data is Map) {
      data = data['data'] ?? data['orders'] ?? [];
    }

    if (data is Map) {
      data = data['data'] ?? [];
    }

    if (data is! List) return [];

    return data
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}
