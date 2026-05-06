import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const String _baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  /// Fetch list of meal categories
  static Future<List<Map<String, String>>> getCategories() async {
    final response = await http.get(Uri.parse('$_baseUrl/categories.php'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List categories = data['categories'] ?? [];
      return categories.map<Map<String, String>>((cat) {
        return {
          'name': cat['strCategory'] as String,
          'thumb': cat['strCategoryThumb'] as String,
        };
      }).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  /// Fetch meals by category using filter endpoint
  static Future<List<Meal>> getMealsByCategory(String category) async {
    final response =
        await http.get(Uri.parse('$_baseUrl/filter.php?c=$category'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List meals = data['meals'] ?? [];
      return meals.map<Meal>((m) => Meal.fromJson(m)).toList();
    } else {
      throw Exception('Failed to load meals');
    }
  }

  /// Fetch meal detail by ID using lookup endpoint
  static Future<MealDetail?> getMealDetail(String id) async {
    final response =
        await http.get(Uri.parse('$_baseUrl/lookup.php?i=$id'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List meals = data['meals'] ?? [];
      if (meals.isNotEmpty) {
        return MealDetail.fromJson(meals[0]);
      }
      return null;
    } else {
      throw Exception('Failed to load meal detail');
    }
  }
}
