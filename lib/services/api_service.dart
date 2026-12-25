import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  final String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> loadCategories() async {
    final data = await _getData('categories.php');
    final List categories = data['categories'] ?? [];

    return categories.map((item) => Category.fromJson(item)).toList();
  }

  Future<List<Meal>> loadMealsByCategory(String category) async {
    final data = await _getData(
      'filter.php?c=${Uri.encodeQueryComponent(category)}',
    );
    final List meals = data['meals'] ?? [];

    return meals.map((item) => Meal.fromJson(item)).toList();
  }

  Future<List<Meal>> searchMeals({
    required String query,
    required String category,
  }) async {
    final data = await _getData(
      'search.php?s=${Uri.encodeQueryComponent(query)}',
    );
    final List meals = data['meals'] ?? [];

    return meals
        .where((item) => item['strCategory'] == category)
        .map((item) => Meal.fromJson(item))
        .toList();
  }

  Future<MealDetail> loadMealDetail(String id) async {
    final data = await _getData('lookup.php?i=$id');

    return MealDetail.fromJson(data['meals'][0]);
  }

  Future<MealDetail> loadRandomMeal() async {
    final data = await _getData('random.php');

    return MealDetail.fromJson(data['meals'][0]);
  }

  Future<Map<String, dynamic>> _getData(String endpoint) async {
    final response = await http.get(Uri.parse('$_baseUrl/$endpoint'));

    if (response.statusCode != 200) {
      throw Exception('Status code: ${response.statusCode}');
    }

    return json.decode(response.body);
  }
}
