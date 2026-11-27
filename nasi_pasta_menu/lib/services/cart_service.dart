
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../utils/api_config.dart';
import 'auth_service.dart';

class CartService {
  static Map<String, String> get _headers => AuthService.headers;

  static List<Map<String, dynamic>> _parseList(dynamic json) {
    dynamic data = json;

    if (data is Map) {
      data = data['data'] ?? data['cart'] ?? data['items'] ?? [];
    }

    if (data is Map) {
      data = data['data'] ?? data['items'] ?? [];
    }

    if (data is! List) return [];

    return data
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<List<Map<String, dynamic>>> getCart() async {
    final response = await http.get(
      Uri.parse(ApiConfig.cart),
      headers: _headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil keranjang: ${response.body}');
    }

    return _parseList(jsonDecode(response.body));
  }

  static Future<void> addToCart({
    required int productId,
    int quantity = 1,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConfig.cart),
      headers: _headers,
      body: jsonEncode({
        'product_id': productId,
        'quantity': quantity,
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(jsonDecode(response.body)['message'] ??
          'Gagal menambahkan produk');
    }
  }

  static Future<void> updateQuantity({
    required int cartItemId,
    required int quantity,
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.cart}/$cartItemId'),
      headers: _headers,
      body: jsonEncode({'quantity': quantity}),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(jsonDecode(response.body)['message'] ??
          'Gagal mengubah jumlah produk');
    }
  }

  static Future<void> removeItem(int cartItemId) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.cart}/$cartItemId'),
      headers: _headers,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal menghapus produk');
    }
  }
}
