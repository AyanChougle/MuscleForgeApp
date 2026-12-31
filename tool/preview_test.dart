import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muscle_forge/app.dart';
import 'package:muscle_forge/core/dates.dart';
import 'package:muscle_forge/core/ids.dart';
import 'package:muscle_forge/data/repositories/repos.dart';
import 'package:muscle_forge/data/workout_data.dart';
import 'package:muscle_forge/models/app_state.dart';
import 'package:muscle_forge/models/food_log.dart';
import 'package:muscle_forge/models/profile.dart';
import 'package:muscle_forge/models/workout.dart';
import 'package:muscle_forge/screens/diary/accuracy_screen.dart';
import 'package:muscle_forge/screens/food_logging/food_detail_screen.dart';
import 'package:muscle_forge/screens/food_logging/food_log_screen.dart';
import 'package:muscle_forge/screens/food_logging/voice_screen.dart';
import 'package:muscle_forge/screens/profile/goals_screen.dart';
import 'package:muscle_forge/screens/profile/profile_screen.dart';
import 'package:muscle_forge/screens/training/workout_session_screen.dart';
import 'package:muscle_forge/theme/app_theme.dart';
import '../test/app_test.dart' show settle, size, start, wrap;

Future<void> fill(Repos r) async {
  final today = dateOnly(DateTime.now());
  const days = {0: [('Poha', 200.0, 0), ('Egg, boiled', 150.0, 0), ('Chapati', 80.0, 1), ('Toor dal', 200.0, 1), ('Paneer', 150.0, 1)],
    1: [('Paneer', 300.0, 1), ('Rice, cooked', 900.0, 3)], 2: [('Chapati', 500.0, 1), ('Chicken breast', 350.0, 3)], 4: [('Paneer', 400.0, 1), ('Oats', 300.0, 0)], 5: [('Biryani, chicken', 1400.0, 3)], 6: [('Milk, toned', 900.0, 0)]};
  for (final e in days.entries) {
    for (final (n, g, m) in e.value) {
      final f = (await r.foods.search(query: n)).first;
      await r.logs.add(FoodLog(clientId: newId(), foodId: f.id, name: f.name, quantity: g, unit: 'g', grams: g, nutrients: f.per100g.forGrams(g), meal: MealType.values[m], day: addDays(today, -e.key), loggedAt: addDays(today, -e.key).add(Duration(hours: 8 + m * 4))));
    }
    if (e.key != 0 && e.key != 6) await r.logs.setComplete(addDays(today, -e.key), true);
  }
  for (final (i, s) in twelveWeekProgram[0].sessions.indexed) {
    await r.workouts.add(CompletedWorkout(clientId: '$i', sessionId: s.id, week: 1, completedAt: DateTime.now().subtract(Duration(days: 1 + i * 2)), durationMinutes: 32 + i, setsCompleted: 12));
  }
  for (final (d, k) in [(80, 62.8), (60, 63.1), (40, 63.5), (20, 64.2), (7, 64.7)]) {
    await r.profile.saveWeight(WeightLog(kg: k, day: addDays(today, -d)));
  }
  await r.profile.save(const Profile(name: 'Ayan C', goalWeightKg: 70));
}

void main() {
  testWidgets('previews', (t) async {
    await t.runAsync(() async {
      final b = FontLoader('Barlow');
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
        b.addFont(rootBundle.load('assets/fonts/Barlow-$w.ttf'));
      }
      await b.load();
      final f = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
      await (FontLoader('MaterialIcons')..addFont(f.readAsBytes().then((x) => ByteData.view(x.buffer)))).load();
    });
    debugDisableShadows = false;
    size(t, 390, 1500);
    final (r, s) = await start(t);
    await t.runAsync(() => fill(r));
    await t.runAsync(s.refresh);
    var n = 0;
    Future<void> snap(String name) async {
      await settle(t);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('out/${(n++).toString().padLeft(2, '0')}_$name.png'));
    }
    final b = (await t.runAsync(() => r.foods.search(query: 'chicken biryani')))!.first;
    final d = (await t.runAsync(() => r.foods.search(query: 'egg dosa')))!.first;
    await t.runAsync(() async {
      final today = dateOnly(DateTime.now());
      for (final (f, g) in [(b, 350.0), (d, 130.0)]) {
        final n = f.per100g.forGrams(g);
        await r.logs.add(FoodLog(clientId: newId(), foodId: f.id, name: f.name, quantity: 1, unit: f == b ? 'plate' : 'piece', grams: g, nutrients: n, meal: MealType.dinner, day: today, loggedAt: DateTime.now(), caloriesLow: n.calories * .7, caloriesHigh: n.calories * 1.3));
      }
      for (var i = 1; i < 25; i++) {
        final day = addDays(today, -i);
        if ((await r.logs.forDay(day)).isEmpty) {
          final n = b.per100g.forGrams(1500);
          await r.logs.add(FoodLog(clientId: newId(), foodId: b.id, name: b.name, quantity: 1500, unit: 'g', grams: 1500, nutrients: n, meal: MealType.lunch, day: day, loggedAt: day));
        }
        await r.logs.setComplete(day, true);
      }
      for (final k in [2, 9, 13, 16, 23]) {
        await r.profile.saveWeight(WeightLog(kg: 65.0, day: addDays(today, -k)));
      }
    });
    await t.pumpWidget(wrap(r, s, const MuscleForgeApp()));
    await snap('home');
    await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Progress')));
    await snap('progress');
    for (final (name, w) in [('biryani', FoodDetailScreen(food: b)), ('search', const FoodLogScreen()), ('accuracy', const AccuracyScreen())]) {
      await t.pumpWidget(wrap(r, s, MaterialApp(debugShowCheckedModeBanner: false, key: ValueKey(name), theme: AppTheme.light, home: w)));
      await settle(t);
      if (name == 'search') await t.enterText(find.byType(TextField).first, 'birayni pulav');
      if (name == 'biryani') await t.tap(find.text('Rich or restaurant'));
      await snap(name);
    }
    debugDisableShadows = true;
  });
}
