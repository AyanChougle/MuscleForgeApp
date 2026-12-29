import '../models/food_log.dart';
import 'nutrition_service.dart';

class NutritionStats {
  final Nutrients? average;
  final int completeDays, calorieGoalDays, proteinGoalDays;
  final DaySummary? highest, lowest;
  const NutritionStats({
    this.average,
    this.completeDays = 0,
    this.calorieGoalDays = 0,
    this.proteinGoalDays = 0,
    this.highest,
    this.lowest,
  });

  /// Protein, carbs and fat as shares of calories, adding up to 1.
  (double, double, double) get macroShares {
    final a = average;
    if (a == null || a.macroCalories == 0) return (0, 0, 0);
    final t = a.macroCalories;
    return (a.protein * 4 / t, a.carbs * 4 / t, a.fat * 9 / t);
  }
}

/// Uses complete days only. Partly logged and unlogged days are left out.
NutritionStats analyse(List<DaySummary> days, Map<DateTime, Nutrients> targets) {
  final done = days.where((d) => d.state == DayState.complete).toList();
  if (done.isEmpty) return const NutritionStats();
  final sorted = [...done]..sort((a, b) => a.total.calories.compareTo(b.total.calories));
  return NutritionStats(
    average: done.fold(Nutrients.zero, (a, d) => a + d.total) * (1 / done.length),
    completeDays: done.length,
    calorieGoalDays: done.where((d) {
      final t = targets[d.day]!.calories;
      return (d.total.calories - t).abs() <= t * 0.05;
    }).length,
    proteinGoalDays: done.where((d) => d.total.protein >= targets[d.day]!.protein).length,
    highest: sorted.last,
    lowest: sorted.first,
  );
}
