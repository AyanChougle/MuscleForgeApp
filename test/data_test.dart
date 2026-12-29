import 'package:flutter_test/flutter_test.dart';
import 'package:muscle_forge/data/exercise_data.dart';
import 'package:muscle_forge/data/nutrition_data.dart';
import 'package:muscle_forge/data/seed/food_seed.dart';
import 'package:muscle_forge/data/workout_data.dart';
import 'package:muscle_forge/models/food.dart';

void main() {
  test('every session uses exercises that exist', () {
    for (final w in twelveWeekProgram) {
      for (final s in w.sessions) {
        for (final id in s.exerciseIds) {
          expect(exerciseMap, contains(id), reason: '${s.id} asks for $id');
        }
      }
    }
  });

  test('all 12 weeks exist, in order, with unique session IDs', () {
    expect(twelveWeekProgram.map((w) => w.weekNumber), List.generate(12, (i) => i + 1));
    final ids = [for (final w in twelveWeekProgram) ...w.sessions.map((s) => s.id)];
    expect(ids.toSet().length, ids.length);
    expect(twelveWeekProgram.every((w) => w.sessions.isNotEmpty), isTrue);
  });

  test('no planned day repeats a meal, and every library meal is used', () {
    for (final d in weeklyMealPlan) {
      expect(d.meals.map((m) => m.id).toSet().length, d.meals.length, reason: d.day);
    }
    final used = {for (final d in weeklyMealPlan) ...d.meals.map((m) => m.id)};
    expect(used, mealLibrary.map((m) => m.id).toSet());
  });

  test('starter foods are plausible', () {
    expect(seedFoodList.map((f) => f.$1).toSet().length, seedFoodList.length);
    for (final (name, category, kcal, p, c, f, units) in seedFoodList) {
      expect(foodCategories, contains(category), reason: name);
      expect(p + c + f, lessThanOrEqualTo(101), reason: name);
      final macros = 4 * p + 4 * c + 9 * f;
      expect((macros - kcal).abs(), lessThanOrEqualTo(kcal * 0.12 + 12), reason: name);
      expect(units.values.every((g) => g > 0), isTrue, reason: name);
    }
  });
}
