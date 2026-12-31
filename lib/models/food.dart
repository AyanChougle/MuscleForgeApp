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
  'Sweets',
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

  /// How far this food's real calories usually land, as a fraction.
  final double spread;

  /// Fat in g per 100 g between light and usual cooking; 0 when it is fixed.
  final double oilStep;

  /// Other names and spellings.
  final String aka;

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
    this.spread = 0.1,
    this.oilStep = 0,
    this.aka = '',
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
    spread: (r['spread'] as num).toDouble(),
    oilStep: (r['oil_step'] as num).toDouble(),
    aka: r['aka'] as String,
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
    'spread': spread,
    'oil_step': oilStep,
    'aka': aka,
  };

  /// Values for one cooking style. Only fat changes, because that is what
  /// differs most between kitchens.
  Nutrients per100gFor(Cooking c) => per100g + _shift(c);

  Nutrients _shift(Cooking c) {
    final g = oilStep * c.steps;
    return Nutrients(g * 9, 0, 0, g);
  }

  /// The same food rebuilt from values that already include [c].
  static Nutrients withoutCooking(Nutrients per100g, double oilStep, Cooking c) =>
      per100g + Nutrients(-9 * oilStep * c.steps, 0, 0, -oilStep * c.steps);

  bool get isLiquid => category == 'Drinks';
}

/// How much oil or ghee went in.
enum Cooking {
  light('light', 'Little oil', -1),
  usual('usual', 'Usual home', 0),
  rich('rich', 'Rich or restaurant', 1.5);

  final String key, label;
  final double steps;
  const Cooking(this.key, this.label, this.steps);
  static Cooking of(String? k) => values.firstWhere((c) => c.key == k, orElse: () => usual);
}

class ServingUnit {
  final String label;
  final double grams;

  /// True for a general guess; false once the user has weighed their own.
  final bool typical;
  const ServingUnit(this.label, this.grams, {this.typical = false});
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
