class IngredientItem {
  final String ingredient;
  final String measure;

  const IngredientItem({required this.ingredient, required this.measure});
}

class MealDetail {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final String? youtubeUrl;
  final List<IngredientItem> ingredients;

  const MealDetail({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    required this.youtubeUrl,
    required this.ingredients,
  });

  factory MealDetail.fromJson(Map<String, dynamic> json) {
    final List<IngredientItem> parsedIngredients = [];

    for (int i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i']?.toString().trim() ?? '';
      final measure = json['strMeasure$i']?.toString().trim() ?? '';
      if (ingredient.isNotEmpty) {
        parsedIngredients.add(
          IngredientItem(ingredient: ingredient, measure: measure),
        );
      }
    }

    final rawYoutube = json['strYoutube']?.toString().trim();

    return MealDetail(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? '',
      category: json['strCategory']?.toString() ?? '',
      area: json['strArea']?.toString() ?? '',
      instructions: json['strInstructions']?.toString() ?? '',
      thumbnail: json['strMealThumb']?.toString() ?? '',
      youtubeUrl: (rawYoutube != null && rawYoutube.isNotEmpty)
          ? rawYoutube
          : null,
      ingredients: parsedIngredients,
    );
  }
}
