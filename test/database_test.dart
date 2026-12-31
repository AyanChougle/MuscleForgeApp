import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muscle_forge/core/dates.dart';
import 'package:muscle_forge/core/ids.dart';
import 'package:muscle_forge/data/database/app_database.dart';
import 'package:muscle_forge/data/repositories/food_repository.dart';
import 'package:muscle_forge/data/repositories/profile_repository.dart';
import 'package:muscle_forge/data/repositories/repos.dart';
import 'package:muscle_forge/data/seed/food_seed.dart';
import 'package:muscle_forge/data/workout_data.dart';
import 'package:muscle_forge/models/app_state.dart';
import 'package:muscle_forge/models/food.dart';
import 'package:muscle_forge/models/food_log.dart';
import 'package:muscle_forge/models/profile.dart';
import 'package:muscle_forge/models/workout.dart';
import 'package:muscle_forge/services/backup_service.dart';
import 'package:muscle_forge/services/day_service.dart';
import 'package:muscle_forge/services/nutrition_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const target = Nutrients(2600, 130, 340, 80);

Future<Repos> openTestRepos({bool setUp = true}) async {
  sqfliteFfiInit();
  final db = await AppDatabase.open(factory: databaseFactoryFfiNoIsolate, path: inMemoryDatabasePath);
  final r = Repos(db);
  if (setUp) await r.profile.setUp(const Profile(name: 'Test User'), 65, 'kg', target, true);
  return r;
}

FoodLog entry(
  DateTime day, {
  double kcal = 425,
  double protein = 27,
  int? foodId,
  String? id,
  MealType meal = MealType.lunch,
}) => FoodLog(
  clientId: id ?? newId(),
  foodId: foodId,
  name: 'Paneer',
  quantity: 150,
  unit: 'g',
  grams: 150,
  nutrients: Nutrients(kcal, protein, 5, 33),
  meal: meal,
  day: day,
  loggedAt: day.add(const Duration(hours: 13)),
);

void main() {
  late Repos r;
  final day = DateTime(2026, 12, 28);
  setUp(() async => r = await openTestRepos());
  tearDown(() => r.db.close());

  test('a new database has the starter foods', () async {
    expect((await r.foods.search(limit: 500)).length, seedFoodList.length);
  });

  test('the same entry saved twice is stored once', () async {
    await r.logs.add(entry(day, id: 'same'));
    await r.logs.add(entry(day, id: 'same'));
    expect(await r.logs.forDay(day), hasLength(1));
  });

  test('changing or hiding a food leaves history alone', () async {
    final id = await r.foods.saveCustom(
      const Food(name: 'My bar', category: 'Snacks', per100g: Nutrients(400, 20, 40, 15)),
    );
    await r.logs.add(entry(day, foodId: id));
    await r.foods.saveCustom(
      Food(id: id, name: 'My bar', category: 'Snacks', per100g: const Nutrients(1, 1, 1, 1)),
    );
    await r.foods.archive(id);
    expect((await r.logs.forDay(day)).single.nutrients.calories, 425);
    expect((await r.foods.search(query: 'my bar')).any((f) => f.id == id), isFalse);
  });

  test('past days keep the target they had', () async {
    await r.profile.saveTarget(const Nutrients(3000, 150, 380, 90), accepted: false, from: DateTime(2100));
    expect((await r.profile.targetFor(DateTime(2099, 12, 31))).calories, 2600);
    expect((await r.profile.targetFor(DateTime(2100))).calories, 3000);
  });

  test('saving a weight never changes targets', () async {
    await r.profile.saveWeight(WeightLog(kg: 90, day: day));
    expect((await r.profile.targetFor(DateTime.now())).calories, 2600);
  });

  test('days are complete only when the user says so', () async {
    await r.logs.add(entry(day));
    Future<List<DayState>> states() async =>
        (await r.logs.summaries(addDays(day, -1), day)).map((s) => s.state).toList();
    expect(await states(), [DayState.none, DayState.partial]);
    await r.logs.setComplete(day, true);
    expect(await states(), [DayState.none, DayState.complete]);
  });

  test('move, copy, delete and undo', () async {
    await r.logs.add(entry(day));
    var l = (await r.logs.forDay(day)).single;
    await r.logs.move(l.id!, MealType.dinner);
    expect(await r.logs.copyMeal(day, MealType.dinner, addDays(day, 1), MealType.dinner), 1);
    l = (await r.logs.forDay(day)).single;
    await r.logs.delete(l.id!);
    expect(await r.logs.forDay(day), isEmpty);
    await r.logs.add(l);
    expect((await r.logs.forDay(day)).single.meal, MealType.dinner);
    expect(await r.logs.forDay(addDays(day, 1)), hasLength(1));
  });

  test('recipes save as a food, update in place and roll back on failure', () async {
    final rajma = (await r.foods.search(query: 'rajma, dry')).first;
    final oil = (await r.foods.search(query: 'cooking oil')).first;
    final id = await r.foods.saveRecipe(
      Recipe(
        name: 'Home rajma',
        cookedWeight: 800,
        servings: 4,
        ingredients: [RecipeIngredient(rajma, 200), RecipeIngredient(oil, 20)],
      ),
    );
    final food = (await r.foods.byId(id))!;
    expect(food.per100g.calories, closeTo((680 + 180) / 8, 0.01));
    expect((await r.foods.units(id)).single.grams, 200);
    final saved = (await r.foods.recipe(food.recipeId!))!;
    expect(saved.ingredients, hasLength(2));
    final again = await r.foods.saveRecipe(
      Recipe(id: saved.id, name: 'Home rajma', cookedWeight: 1000, servings: 4, ingredients: saved.ingredients),
    );
    expect(again, id);
    expect((await r.foods.search(filter: FoodFilter.recipes)), hasLength(1));

    const ghost = Food(id: 99999, name: 'x', category: 'Snacks', per100g: Nutrients.zero);
    await expectLater(
      r.foods.saveRecipe(
        const Recipe(name: 'Broken', cookedWeight: 100, servings: 1, ingredients: [RecipeIngredient(ghost, 10)]),
      ),
      throwsA(isA<DatabaseException>()),
    );
    expect(await r.db.query('recipes'), hasLength(1));
  });

  test('search handles symbols and food preferences', () async {
    expect(await r.foods.search(query: '%'), isEmpty);
    expect(await r.foods.search(query: "'"), isEmpty);
    final veg = await r.foods.search(hiddenCategories: hiddenCategoriesFor('vegetarian'), limit: 500);
    expect(veg.any((f) => f.category == 'Meat and fish' || f.category == 'Eggs'), isFalse);
  });

  test('a version 1 database upgrades and keeps everything', () async {
    sqfliteFfiInit();
    final dir = await Directory.systemTemp.createTemp('mf');
    final path = '${dir.path}/old.db';
    final old = await databaseFactoryFfiNoIsolate.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          for (final s in AppDatabase.v1) {
            await db.execute(s);
          }
        },
      ),
    );
    await old.insert('users', {'id': 1, 'name': 'Old', 'created_at': 'x'});
    await old.insert('nutrition_targets', {'user_id': 1, 'calories': 2600, 'protein': 130, 'carbohydrates': 340, 'fat': 80, 'origin': 'manual', 'effective_date': '2026-01-01'});
    await old.insert('foods', {'id': 7, 'name': 'Idli', 'category': 'Regional dishes', 'calories_per_100g': 1, 'protein_per_100g': 1, 'carbs_per_100g': 1, 'fat_per_100g': 0, 'source': seedSource, 'source_version': 'old', 'source_ref': 'Idli', 'quality': 'typical_recipe', 'is_favourite': 1});
    await old.insert('serving_units', {'food_id': 7, 'label': 'piece', 'grams': 62});
    final row = entry(day, foodId: 7).toRow()..removeWhere((k, _) => k.startsWith('calories_') || k == 'cooking');
    await old.insert('food_logs', row);
    await old.close();

    final up = Repos(await AppDatabase.open(factory: databaseFactoryFfiNoIsolate, path: path));
    final idli = (await up.foods.byId(7))!;
    expect((idli.favourite, idli.per100g.calories), (true, 135));
    final piece = (await up.foods.units(7)).firstWhere((u) => u.label == 'piece');
    expect((piece.grams, piece.typical), (62, false), reason: 'own weight is kept');
    final log = (await up.logs.forDay(day)).single;
    expect((log.nutrients.calories, log.caloriesLow), (425, null));
    expect((await up.foods.search(limit: 500)).length, seedFoodList.length);
    expect(File('$path.v1.bak').existsSync(), isTrue);
    await up.db.close();
    await dir.delete(recursive: true);
  });

  test('a day adds up its range, and copies keep it', () async {
    final l = entry(day);
    await r.logs.add(
      FoodLog(clientId: 'r', name: l.name, quantity: 1, unit: 'plate', grams: 350, nutrients: l.nutrients, meal: l.meal, day: day, loggedAt: l.loggedAt, caloriesLow: 300, caloriesHigh: 550, cooking: Cooking.rich),
    );
    await r.logs.add(entry(day));
    final d = await DayData.load(r, day);
    expect((d.low, d.high, d.hasRange), (725, 975, true));
    await r.logs.copyMeal(day, MealType.lunch, addDays(day, 1), MealType.lunch);
    final copy = (await r.logs.forDay(addDays(day, 1))).firstWhere((x) => x.caloriesLow != null);
    expect((copy.caloriesHigh, copy.cooking), (550, Cooking.rich));
  });

  test('exercise calories count only when turned on', () async {
    final now = DateTime.now();
    await r.workouts.add(
      CompletedWorkout(clientId: 'w', sessionId: 'w1_d1', week: 1, completedAt: now, durationMinutes: 40, setsCompleted: 12),
    );
    expect((await DayData.load(r, dateOnly(now))).calorieTarget, 2600);
    await r.profile.save(const Profile(name: 'Test User', addExerciseCalories: true));
    expect((await DayData.load(r, dateOnly(now))).calorieTarget, greaterThan(2700));
  });

  group('programme', () {
    CompletedWorkout done(WorkoutSession s, [DateTime? at, String? id]) => CompletedWorkout(
      clientId: id ?? newId(),
      sessionId: s.id,
      week: s.week,
      completedAt: at ?? DateTime(2026, 12, 28, 9),
      durationMinutes: 30,
      setsCompleted: 12,
    );

    test('survives a restart and finishing twice counts once', () async {
      final s = twelveWeekProgram.first.sessions.first;
      await r.workouts.add(done(s, null, 'one'));
      await r.workouts.add(done(s, null, 'one'));
      final fresh = await AppState.load(Repos(r.db));
      expect(fresh.totalWorkoutsCompleted, 1);
      expect(fresh.isWorkoutCompleted(s.id), isTrue);
    });

    test('a week ends when its own sessions are done, through week 12', () async {
      final state = AppState(r);
      for (final w in twelveWeekProgram) {
        await state.refresh();
        expect(state.currentWeek, w.weekNumber);
        expect(state.nextSession!.id, w.sessions.first.id);
        for (final s in w.sessions) {
          await r.workouts.add(done(s));
        }
      }
      await state.refresh();
      expect(state.programmeComplete, isTrue);
      expect(state.overallProgressPercent, 1);
      expect(state.nextSession, isNull);
      state.dispose();
    });

    test("Monday's own workouts count on Monday", () async {
      await r.workouts.add(done(twelveWeekProgram.first.sessions.first, DateTime(2026, 12, 28, 7)));
      await r.workouts.add(done(twelveWeekProgram.first.sessions.last, DateTime(2026, 12, 27, 23)));
      final state = await AppState.load(r);
      expect(state.workoutsInWeekOf(DateTime(2026, 12, 28, 21)), 1);
      state.dispose();
    });
  });

  group('backup', () {
    test('round trip restores everything', () async {
      await r.logs.add(entry(day));
      await r.logs.setComplete(day, true);
      final service = BackupService(r);
      final bytes = await service.create();
      final other = await openTestRepos(setUp: false);
      final target = BackupService(other);
      await target.restore(target.read(bytes));
      expect((await other.logs.forDay(day)).single.name, 'Paneer');
      expect((await other.logs.summaries(day, day)).single.state, DayState.complete);
      expect((await other.profile.load())!.name, 'Test User');
      expect((await other.foods.search(limit: 500)).length, seedFoodList.length);
      await other.db.close();
    });

    test('a version 1 backup gains the new foods', () async {
      final service = BackupService(r);
      final data = (jsonDecode(utf8.decode(await service.create())) as Map)['data'] as Map<String, dynamic>;
      for (final f in data['foods'] as List) {
        (f as Map).removeWhere((k, _) => const {'spread', 'oil_step', 'aka'}.contains(k));
      }
      (data['foods'] as List).removeRange(60, (data['foods'] as List).length);
      data['serving_units'] = <Object>[];
      final b = service.read(
        Uint8List.fromList(
          utf8.encode(jsonEncode({'app': 'MuscleForge', 'schema': 1, 'created_at': '2026-12-30T00:00:00Z', 'sha256': sha256.convert(utf8.encode(jsonEncode(data))).toString(), 'data': data})),
        ),
      );
      await service.restore(b);
      expect((await r.foods.search(limit: 500)).length, seedFoodList.length);
      expect((await r.foods.search(query: 'biryani')).first.oilStep, greaterThan(0));
    });

    test('damaged, foreign and newer files are refused', () async {
      final service = BackupService(r);
      final text = utf8.decode(await service.create());
      Uint8List b(String s) => Uint8List.fromList(utf8.encode(s));
      for (final bad in [
        b('hello'),
        b('{}'),
        b(text.replaceFirst('Test User', 'Someone')),
        b(text.replaceFirst('"schema":${AppDatabase.version}', '"schema":99')),
      ]) {
        expect(() => service.read(bad), throwsA(isA<BackupException>()));
      }
    });

    test('a restore that fails keeps the current data', () async {
      await r.logs.add(entry(day));
      final service = BackupService(r);
      final b = service.read(await service.create());
      b.tables['food_logs']!.add({'id': 5000, 'nonsense': 1});
      await expectLater(service.restore(b), throwsA(anything));
      expect(await r.logs.forDay(day), hasLength(1));
      expect(await r.profile.load(), isNotNull);
    });
  });
}
