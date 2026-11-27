
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/api_config.dart';

class AuthService {
  static String? token;

  static const String _tokenKey = 'auth_token';

  // Memuat token saat aplikasi pertama kali dibuka.
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString(_tokenKey);
  }

  // Menyimpan token ke penyimpanan lokal.
  static Future<void> _saveToken(String value) async {
    token = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, value);
  }

  // Menghapus token lokal.
  static Future<void> clearSession() async {
    token = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // Header API.
  static Map<String, String> get headers {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Mengolah response Laravel.
  static Map<String, dynamic> _handleResponse(
    http.Response response,
  ) {
    final Map<String, dynamic> result =
        jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return result;
    }

    String message = result['message'] ?? 'Terjadi kesalahan';

    if (result['errors'] != null) {
      final errors = result['errors'] as Map;
      message = errors.values
          .expand((e) => e as List)
          .join('\n');
    }

    throw Exception(message);
  }

  // LOGIN.
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConfig.login),
      headers: headers,
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final result = _handleResponse(response);

    final newToken =
        result['token'] ?? result['data']?['token'];

    if (newToken == null) {
      throw Exception('Token login tidak ditemukan');
    }

    await _saveToken(newToken.toString());

    return result;
  }

  // REGISTER.
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConfig.register),
      headers: headers,
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      }),
    );

    final result = _handleResponse(response);

    final newToken =
        result['token'] ?? result['data']?['token'];

    if (newToken != null) {
      await _saveToken(newToken.toString());
    }

    return result;
  }

  // LOGOUT.
  static Future<void> logout() async {
    try {
      if (token != null) {
        final response = await http.post(
          Uri.parse(ApiConfig.logout),
          headers: headers,
        );

        _handleResponse(response);
      }
    } finally {
      await clearSession();
    }
  }

  // MENGAMBIL PROFIL.
  static Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse(ApiConfig.profile),
      headers: headers,
    );

    return _handleResponse(response);
  }

  // MENGUBAH PROFIL.
  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    XFile? profileImage,
  }) async {
    if (profileImage == null) {
      final response = await http.put(
        Uri.parse(ApiConfig.updateProfile),
        headers: headers,
        body: jsonEncode({
          'name': name,
          'email': email,
        }),
      );

      return _handleResponse(response);
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(ApiConfig.updateProfile),
    )
      ..headers['Accept'] = 'application/json'
      ..fields['_method'] = 'PUT'
      ..fields['name'] = name
      ..fields['email'] = email;

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.files.add(
      http.MultipartFile.fromBytes(
        'profile_image',
        await profileImage.readAsBytes(),
        filename: profileImage.name,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(
      streamedResponse,
    );

    return _handleResponse(response);
  }
}