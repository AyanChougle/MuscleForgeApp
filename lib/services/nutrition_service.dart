import 'dart:math' as math;

class Nutrients {
  final double calories, protein, carbs, fat;
  const Nutrients(this.calories, this.protein, this.carbs, this.fat);
  static const zero = Nutrients(0, 0, 0, 0);

  Nutrients operator +(Nutrients o) =>
      Nutrients(calories + o.calories, protein + o.protein, carbs + o.carbs, fat + o.fat);
  Nutrients operator *(double f) => Nutrients(calories * f, protein * f, carbs * f, fat * f);

  /// Treats these values as "per 100 g".
  Nutrients forGrams(double grams) => this * (grams / 100);

  double get macroCalories => 4 * protein + 4 * carbs + 9 * fat;
}

enum Goal {
  muscleGain('muscle_gain', 'Muscle gain'),
  maintain('maintain', 'Maintain'),
  fatLoss('fat_loss', 'Fat loss'),
  custom('custom', 'Custom');

  final String key, label;
  const Goal(this.key, this.label);
  static Goal of(String? k) => values.firstWhere((g) => g.key == k, orElse: () => muscleGain);
}

class TargetSuggestion {
  final Nutrients target;
  final String explanation;
  const TargetSuggestion(this.target, this.explanation);
}

class NutritionService {
  static double remaining(double target, double consumed) => math.max(0, target - consumed);
  static double over(double target, double consumed) => math.max(0, consumed - target);

  static Nutrients recipePer100g(Iterable<Nutrients> ingredients, double cookedWeight) {
    if (cookedWeight <= 0) throw ArgumentError('Cooked weight must be above 0');
    return ingredients.fold(Nutrients.zero, (a, b) => a + b) * (100 / cookedWeight);
  }

  /// True when macros and the calorie target differ by more than 5%.
  static bool macrosConflict(Nutrients t) =>
      t.calories > 0 && (t.macroCalories - t.calories).abs() / t.calories > 0.05;

  /// The starting point taught in the app's own Science section: about 40 kcal
  /// per kg to gain, which already includes a surplus of about 400 kcal.
  /// Returns null when a suggestion would not be appropriate.
  static TargetSuggestion? suggest(Goal goal, double weightKg, {int? birthYear, DateTime? now}) {
    if (goal == Goal.custom || weightKg < 30 || weightKg > 300) return null;
    if (birthYear != null && (now ?? DateTime.now()).year - birthYear <= 18) return null;
    final gain = weightKg * 40;
    final (raw, why) = switch (goal) {
      Goal.maintain => (gain - 400, '× 40, minus the 400 kcal used for gaining'),
      Goal.fatLoss => (gain - 800, '× 40, minus 800 kcal'),
      _ => (gain, '× 40'),
    };
    final kcal = (math.max(1500, raw) / 10).round() * 10.0;
    final protein = (weightKg * 2).roundToDouble();
    final fat = (kcal * 0.28 / 9).roundToDouble();
    final carbs = math.max(0, (kcal - protein * 4 - fat * 9) / 4).roundToDouble();
    final kg = weightKg.toStringAsFixed(1).replaceAll('.0', '');
    return TargetSuggestion(
      Nutrients(kcal, protein, carbs, fat),
      'Calories: $kg kg $why${raw < 1500 ? ', raised to the 1,500 kcal minimum used here' : ''}. '
      'Protein: $kg kg × 2 g. Fat is 28% of calories and carbs fill the rest.',
    );
  }

  /// Moderate bodyweight training, 3.8 MET. Only used when the user opts in.
  static double exerciseCalories(double weightKg, int minutes) => 3.8 * weightKg * minutes / 60;
}
