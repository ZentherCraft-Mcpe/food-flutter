import 'dart:convert';

import 'package:http/http.dart' as http;

import '../utils/api_config.dart';
import 'auth_service.dart';

class AdminService {
  static Map<String, String> get headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer ${AuthService.token}',
  };

  static List<dynamic> extractList(dynamic decoded) {
    if (decoded is List) return decoded;

    if (decoded is Map) {
      dynamic data = decoded['data'] ?? decoded['products'];

      if (data is List) return data;

      if (data is Map) {
        data = data['data'] ?? data['products'];
        if (data is List) return data;
      }
    }

    throw const FormatException('Format data produk Admin tidak valid');
  }

  static Future<Map<String, dynamic>> getDashboard() async {
    final response = await http.get(
      Uri.parse(ApiConfig.adminDashboard),
      headers: headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil dashboard: ${response.body}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw const FormatException('Format data dashboard tidak valid');
    }

    final data = decoded['data'] ?? decoded;
    if (data is! Map) {
      throw const FormatException('Format data dashboard tidak valid');
    }

    return Map<String, dynamic>.from(data);
  }

  static Future<List<dynamic>> getProducts() async {
    final products = <dynamic>[];
    var page = 1;

    while (true) {
      final uri = Uri.parse(ApiConfig.adminProducts)
          .replace(queryParameters: {'page': '$page'});
      final response = await http.get(uri, headers: headers);

      if (response.statusCode != 200) {
        throw Exception('Gagal mengambil produk: ${response.body}');
      }

      final decoded = jsonDecode(response.body);
      dynamic pagination = decoded;
      if (decoded is Map) {
        pagination = decoded['data'];
      }

      if (pagination is Map && pagination['data'] is List) {
        products.addAll(pagination['data'] as List);
        final currentPage = int.tryParse(pagination['current_page'].toString());
        final lastPage = int.tryParse(pagination['last_page'].toString());

        if (currentPage == null ||
            lastPage == null ||
            currentPage >= lastPage) {
          return products;
        }
        page = currentPage + 1;
        continue;
      }

      products.addAll(extractList(decoded));
      return products;
    }
  }

  static Future<void> addProduct({
    required String name,
    required String category,
    required String description,
    required double price,
    required int stock,
    String image = '',
  }) async {
    final response = await http.post(
      Uri.parse(ApiConfig.adminProducts),
      headers: headers,
      body: jsonEncode({
        'name': name,
        'category': category,
        'description': description,
        'image': image.isEmpty ? null : image,
        'price': price,
        'stock': stock,
        'is_available': stock > 0,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Gagal menambahkan produk: ${response.body}');
    }
  }

  static Future<void> updateProduct(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.adminProducts}/$id'),
      headers: headers,
      body: jsonEncode(data),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal mengubah produk: ${response.body}');
    }
  }

  static Future<void> deleteProduct(int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.adminProducts}/$id'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus produk: ${response.body}');
    }
  }
}
