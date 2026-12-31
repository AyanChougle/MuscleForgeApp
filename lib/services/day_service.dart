import '../core/dates.dart';
import '../data/repositories/repos.dart';
import '../models/food_log.dart';
import 'nutrition_service.dart';

/// Everything needed to show one day.
class DayData {
  final DateTime day;
  final List<FoodLog> logs;
  final Nutrients target;
  final double exerciseCalories;
  final bool complete;
  const DayData(this.day, this.logs, this.target, this.exerciseCalories, this.complete);

  Nutrients get total => logs.fold(Nutrients.zero, (a, l) => a + l.nutrients);
  double get calorieTarget => target.calories + exerciseCalories;
  double get remaining => NutritionService.remaining(calorieTarget, total.calories);
  double get over => NutritionService.over(calorieTarget, total.calories);
  /// Everything low or everything high: the widest honest range for the day.
  double get low => logs.fold(0, (a, l) => a + (l.caloriesLow ?? l.nutrients.calories));
  double get high => logs.fold(0, (a, l) => a + (l.caloriesHigh ?? l.nutrients.calories));
  bool get hasRange => high - low >= 20;
  List<FoodLog> of(MealType m) => logs.where((l) => l.meal == m).toList();
  double caloriesOf(MealType m) => of(m).fold(0, (a, l) => a + l.nutrients.calories);

  static Future<DayData> load(Repos r, DateTime day) async {
    final logs = await r.logs.forDay(day);
    final target = await r.profile.targetFor(day);
    final summary = (await r.logs.summaries(day, day)).single;
    var extra = 0.0;
    // Exercise calories are only added when the user has turned that on.
    if ((await r.profile.load())?.addExerciseCalories ?? false) {
      final weights = await r.profile.weights();
      if (weights.isNotEmpty) {
        final minutes = (await r.workouts.all())
            .where((w) => dayKey(w.completedAt) == dayKey(day))
            .fold(0, (a, w) => a + w.durationMinutes);
        extra = NutritionService.exerciseCalories(weights.first.kg, minutes);
      }
    }
    return DayData(day, logs, target, extra, summary.state == DayState.complete);
  }
}
