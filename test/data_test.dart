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
    for (final w in twelveWeekProgram) {
      expect(w.sessions.length, lessThanOrEqualTo(4), reason: 'week ${w.weekNumber} leaves rest days');
      for (final (i, s) in w.sessions.indexed) {
        expect((s.week, s.day), (w.weekNumber, i + 1), reason: s.id);
        expect(s.exerciseIds.toSet().length, s.exerciseIds.length, reason: s.id);
        expect(s.sets ?? 3, inInclusiveRange(2, 4), reason: s.id);
        expect(s.estimatedMinutes, inInclusiveRange(10, 60), reason: s.id);
      }
    }
    // Each week trains something different, rather than repeating one.
    String plan(int w) => twelveWeekProgram[w].sessions.map((s) => s.exerciseIds.join()).join();
    expect({for (var w = 0; w < 12; w++) plan(w)}.length, 12);
  });

  test('no planned day repeats a meal, and every library meal is used', () {
    for (final d in weeklyMealPlan) {
      expect(d.meals.map((m) => m.id).toSet().length, d.meals.length, reason: d.day);
    }
    final used = {for (final d in weeklyMealPlan) ...d.meals.map((m) => m.id)};
    expect(used, mealLibrary.map((m) => m.id).toSet());
  });

  test('starter foods are plausible', () {
    expect(seedFoodList.map((f) => f.name).toSet().length, seedFoodList.length);
    for (final f in seedFoodList) {
      expect(foodCategories, contains(f.category), reason: f.name);
      expect(f.protein + f.carbs + f.fat, lessThanOrEqualTo(101), reason: f.name);
      final macros = 4 * f.protein + 4 * f.carbs + 9 * f.fat;
      expect((macros - f.kcal).abs(), lessThanOrEqualTo(f.kcal * 0.12 + 12), reason: f.name);
      expect(f.oil, lessThanOrEqualTo(f.fat), reason: '${f.name}: little oil would go below zero fat');
      expect(f.spread, inInclusiveRange(0.01, 0.35), reason: f.name);
      expect(f.portions.values.every((g) => g > 0), isTrue, reason: f.name);
    }
  });
}
