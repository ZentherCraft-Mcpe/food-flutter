import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product_model.dart';
import '../utils/api_config.dart';
import 'auth_service.dart';

class ProductService {
  static Future<List<Product>> getProducts({String search = ''}) async {
    final token = AuthService.token;

    if (token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final products = <Product>[];
    var page = 1;

    while (true) {
      final queryParameters = <String, String>{'page': '$page'};
      if (search.isNotEmpty) {
        queryParameters['search'] = search;
      }

      final uri = Uri.parse(ApiConfig.products)
          .replace(queryParameters: queryParameters);
      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Gagal mengambil produk: ${response.body}');
      }

      final decoded = jsonDecode(response.body);
      dynamic data = decoded;
      if (data is Map) {
        data = data['data'] ?? data['products'];
      }

      if (data is List) {
        products.addAll(_parseProducts(data));
        return products;
      }

      if (data is! Map || data['data'] is! List) {
        throw const FormatException('Format data produk tidak valid');
      }

      products.addAll(_parseProducts(data['data'] as List));

      final currentPage = int.tryParse(data['current_page'].toString());
      final lastPage = int.tryParse(data['last_page'].toString());
      if (currentPage == null || lastPage == null) {
        return products;
      }
      if (currentPage >= lastPage) {
        return products;
      }
      page = currentPage + 1;
    }
  }

  static List<Product> _parseProducts(List<dynamic> data) {
    return data.map<Product>((item) {
      if (item is! Map) {
        throw const FormatException('Format data produk tidak valid');
      }
      return Product.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }
}
