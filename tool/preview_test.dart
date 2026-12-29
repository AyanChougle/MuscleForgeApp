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
import 'package:muscle_forge/screens/diary/diary_screen.dart';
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
    await t.pumpWidget(wrap(r, s, const MuscleForgeApp()));
    await snap('home');
    for (final tab in ['Exercises', 'Nutrition', 'Progress']) {
      await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)));
      await snap(tab);
    }
    for (final x in ['Weight', 'Programme']) {
      await t.tap(find.text(x).first);
      await snap(x);
    }
    final paneer = (await t.runAsync(() => r.foods.search(query: 'paneer')))!.first;
    for (final (name, w) in [
      ('log', const FoodLogScreen()),
      ('food', FoodDetailScreen(food: paneer)),
      ('voice', const VoiceScreen()),
      ('diary', const DiaryScreen()),
      ('session', WorkoutSessionScreen(session: twelveWeekProgram[1].sessions.first)),
      ('goals', const GoalsScreen()),
      ('profile', const ProfileScreen()),
    ]) {
      await t.pumpWidget(wrap(r, s, MaterialApp(debugShowCheckedModeBanner: false, key: ValueKey(name), theme: AppTheme.light, home: w)));
      await settle(t);
      if (name == 'voice') {
        await t.enterText(find.byType(TextField), 'Two chapatis, one bowl dal and 150 grams paneer');
        await t.pump();
        await t.tap(find.text('Find foods'));
      }
      if (name == 'diary') {
        await t.tap(find.text('Week'));
      }
      await snap(name);
      if (name == 'diary') {
        await t.tap(find.text('Month'));
        await snap('month');
      }
    }
    debugDisableShadows = true;
  });
}
