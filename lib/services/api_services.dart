import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_details.dart';

class ApiService {
  static Future<List<Category>> getCategories() async {
    final response = await http.get(
      Uri.parse(
        'https://www.themealdb.com/api/json/v1/1/categories.php',
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List categories = data['categories'];

      return categories
          .map((json) => Category.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  static Future<List<Meal>> getMealsByCategory(String category) async {
    final response = await http.get(
      Uri.https(
        'www.themealdb.com',
        '/api/json/v1/1/filter.php',
        {'c': category},
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      return meals.map((json) => Meal.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load meals');
    }
  }

  static Future<List<Meal>> searchMeals(
      String query, String category) async {
    final response = await http.get(
      Uri.https(
        'www.themealdb.com',
        '/api/json/v1/1/search.php',
        {'s': query},
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      return meals
          .map((json) => Meal.fromJson(json))
          .where((meal) => meal.category == category)
          .toList();
    } else {
      throw Exception('Failed to search meals');
    }
  }

  static Future<MealDetails> getMealDetails(String id) async {
    final response = await http.get(
      Uri.https(
        'www.themealdb.com',
        '/api/json/v1/1/lookup.php',
        {'i': id},
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      if (meals.isEmpty) {
        throw Exception('Meal not found');
      }

      return MealDetails.fromJson(meals.first);
    } else {
      throw Exception('Failed to load meal details');
    }
  }

  static Future<MealDetails> getRandomMeal() async {
    final response = await http.get(
      Uri.parse(
        'https://www.themealdb.com/api/json/v1/1/random.php',
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      if (meals.isEmpty) {
        throw Exception('Meal not found');
      }

      return MealDetails.fromJson(meals.first);
    } else {
      throw Exception('Failed to load random meal');
    }
  }
}