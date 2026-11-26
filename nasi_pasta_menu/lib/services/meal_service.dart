
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal_model.dart';

class MealService {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  Future<List<Meal>> searchMeals(String query) async {
    final url = Uri.https(
      'www.themealdb.com',
      '/api/json/v1/1/search.php',
      {'s': query},
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['meals'] == null) {
        return [];
      }

      final meals = (data['meals'] as List?) ?? [];

      return meals
          .whereType<Map>()
          .map((item) => Meal.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } else {
      throw Exception('Gagal mengambil data makanan');
    }
  }

  Future<Meal?> getMealById(String id) async {
    final url = Uri.https(
      'www.themealdb.com',
      '/api/json/v1/1/lookup.php',
      {'i': id},
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['meals'] == null || data['meals'].isEmpty) {
        return null;
      }

      final meals = data['meals'] as List?;
      if (meals == null || meals.isEmpty) return null;

      final meal = meals.first;

      if (meal is! Map) return null;

      return Meal.fromJson(Map<String, dynamic>.from(meal));
    } else {
      throw Exception('Gagal mengambil detail makanan');
    }
  }
}
