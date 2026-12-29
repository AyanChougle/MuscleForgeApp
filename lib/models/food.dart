import '../services/nutrition_service.dart';

/// Where a food's values came from. Estimates are never shown as verified.
enum FoodQuality {
  database('database', 'Database'),
  typical('typical_recipe', 'Typical value'),
  user('user', 'Yours');

  final String key, label;
  const FoodQuality(this.key, this.label);
  static FoodQuality of(String k) => values.firstWhere((q) => q.key == k);
}

const foodCategories = [
  'Rice and grains',
  'Dal and legumes',
  'Vegetables',
  'Fruits',
  'Dairy and alternatives',
  'Eggs',
  'Meat and fish',
  'Snacks',
  'Drinks',
  'Regional dishes',
];

class Food {
  final int? id;
  final String name, category, source, sourceVersion;
  final Nutrients per100g;
  final FoodQuality quality;
  final bool favourite;
  final int? recipeId;

  const Food({
    this.id,
    required this.name,
    required this.category,
    required this.per100g,
    this.source = 'user',
    this.sourceVersion = '1',
    this.quality = FoodQuality.user,
    this.favourite = false,
    this.recipeId,
  });

  factory Food.fromRow(Map<String, Object?> r) => Food(
    id: r['id'] as int,
    name: r['name'] as String,
    category: r['category'] as String,
    per100g: Nutrients(
      (r['calories_per_100g'] as num).toDouble(),
      (r['protein_per_100g'] as num).toDouble(),
      (r['carbs_per_100g'] as num).toDouble(),
      (r['fat_per_100g'] as num).toDouble(),
    ),
    source: r['source'] as String,
    sourceVersion: r['source_version'] as String,
    quality: FoodQuality.of(r['quality'] as String),
    favourite: r['is_favourite'] == 1,
    recipeId: r['source'] == 'recipe' ? int.tryParse('${r['source_ref']}') : null,
  );

  Map<String, Object?> toRow() => {
    'name': name,
    'category': category,
    'calories_per_100g': per100g.calories,
    'protein_per_100g': per100g.protein,
    'carbs_per_100g': per100g.carbs,
    'fat_per_100g': per100g.fat,
    'source': source,
    'source_version': sourceVersion,
    'quality': quality.key,
    'is_favourite': favourite ? 1 : 0,
  };

  bool get isLiquid => category == 'Drinks';
}

class ServingUnit {
  final String label;
  final double grams;
  const ServingUnit(this.label, this.grams);
}

class RecipeIngredient {
  final Food food;
  final double grams;
  const RecipeIngredient(this.food, this.grams);
  Nutrients get nutrients => food.per100g.forGrams(grams);
}

class Recipe {
  final int? id;
  final String name;
  final double cookedWeight, servings;
  final List<RecipeIngredient> ingredients;
  const Recipe({
    this.id,
    required this.name,
    required this.cookedWeight,
    required this.servings,
    required this.ingredients,
  });
  Nutrients get total => ingredients.fold(Nutrients.zero, (a, i) => a + i.nutrients);
  Nutrients get per100g =>
      NutritionService.recipePer100g(ingredients.map((i) => i.nutrients), cookedWeight);
  double get servingGrams => cookedWeight / servings;
}
