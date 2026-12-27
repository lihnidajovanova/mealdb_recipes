import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category_model.dart';
import '../models/meal_detail_model.dart';
import '../models/meal_summary_model.dart';

class MealApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> fetchCategories() async {
    final uri = Uri.parse('$_baseUrl/categories.php');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Грешка при вчитување категории (${response.statusCode})',
      );
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    final list = data['categories'] as List<dynamic>? ?? [];
    return list
        .map((item) => Category.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MealSummary>> fetchMealsByCategory(String category) async {
    final uri = Uri.parse(
      '$_baseUrl/filter.php?c=${Uri.encodeComponent(category)}',
    );
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Грешка при вчитување јадења (${response.statusCode})');
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    final list = data['meals'] as List<dynamic>? ?? [];
    return list
        .map((item) => MealSummary.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MealDetail>> searchMeals(String query) async {
    final uri = Uri.parse(
      '$_baseUrl/search.php?s=${Uri.encodeComponent(query)}',
    );
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Грешка при пребарување рецепти (${response.statusCode})',
      );
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    final list = data['meals'] as List<dynamic>?;
    if (list == null) return [];

    return list
        .map((item) => MealDetail.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<MealDetail?> fetchMealById(String id) async {
    final uri = Uri.parse('$_baseUrl/lookup.php?i=${Uri.encodeComponent(id)}');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Грешка при вчитување рецепт (${response.statusCode})');
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    final list = data['meals'] as List<dynamic>?;
    if (list == null || list.isEmpty) return null;

    return MealDetail.fromJson(list.first as Map<String, dynamic>);
  }

  Future<MealDetail?> fetchRandomMeal() async {
    final uri = Uri.parse('$_baseUrl/random.php');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Грешка при вчитување рандом рецепт (${response.statusCode})',
      );
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    final list = data['meals'] as List<dynamic>?;
    if (list == null || list.isEmpty) return null;

    return MealDetail.fromJson(list.first as Map<String, dynamic>);
  }
}
