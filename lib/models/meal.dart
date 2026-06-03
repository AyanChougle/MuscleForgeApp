// lib/models/meal.dart

class Ingredient {
  final String name;
  final String amount;
  final double cost; // approximate cost in USD

  const Ingredient({
    required this.name,
    required this.amount,
    required this.cost,
  });
}

class Meal {
  final String id;
  final String name;
  final String emoji;
  final String mealType; // breakfast, lunch, dinner, snack
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double estimatedCost;
  final List<Ingredient> ingredients;
  final List<String> instructions;
  final String whyItHelps;
  final int prepMinutes;

  const Meal({
    required this.id,
    required this.name,
    required this.emoji,
    required this.mealType,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.estimatedCost,
    required this.ingredients,
    required this.instructions,
    required this.whyItHelps,
    required this.prepMinutes,
  });
}

class DayMealPlan {
  final String day;
  final List<Meal> meals;

  const DayMealPlan({required this.day, required this.meals});

  int get totalCalories => meals.fold(0, (sum, m) => sum + m.calories);
  double get totalProtein => meals.fold(0.0, (sum, m) => sum + m.proteinG);
  double get totalCost => meals.fold(0.0, (sum, m) => sum + m.estimatedCost);
}
