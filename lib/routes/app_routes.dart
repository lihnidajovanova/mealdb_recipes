import 'package:flutter/material.dart';

import '../models/category_model.dart';
import '../models/meal_detail_model.dart';
import '../screens/categories_screen.dart';
import '../screens/meal_detail_screen.dart';
import '../screens/meals_by_category_screen.dart';

class MealDetailArgs {
  final String? mealId;
  final MealDetail? meal;
  final String title;

  const MealDetailArgs.fromId(this.mealId, {this.title = 'Детален рецепт'})
    : meal = null;

  const MealDetailArgs.fromMeal(this.meal, {this.title = 'Рецепт на денот'})
    : mealId = null;
}

class AppRoutes {
  static const String home = '/';
  static const String categoryMeals = '/category-meals';
  static const String mealDetail = '/meal-detail';

  static Map<String, WidgetBuilder> get builders => {
    home: (_) => const CategoriesScreen(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case categoryMeals:
        final category = settings.arguments as Category;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => MealsByCategoryScreen(category: category),
        );
      case mealDetail:
        final args = settings.arguments as MealDetailArgs;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => args.meal != null
              ? MealDetailScreen.fromMeal(meal: args.meal!, title: args.title)
              : MealDetailScreen.fromId(mealId: args.mealId!),
        );
      default:
        return null;
    }
  }
}
