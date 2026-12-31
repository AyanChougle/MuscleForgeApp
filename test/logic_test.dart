import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:muscle_forge/core/dates.dart';
import 'package:muscle_forge/core/format.dart';
import 'package:muscle_forge/data/seed/food_seed.dart';
import 'package:muscle_forge/models/food.dart';
import 'package:muscle_forge/models/food_log.dart';
import 'package:muscle_forge/models/profile.dart';
import 'package:muscle_forge/services/analytics_service.dart';
import 'package:muscle_forge/services/backup_service.dart';
import 'package:muscle_forge/services/calorie_check.dart';
import 'package:muscle_forge/services/calorie_range.dart';
import 'package:muscle_forge/services/food_search.dart';
import 'package:muscle_forge/services/meal_parser.dart';
import 'package:muscle_forge/services/nutrition_service.dart';
import 'package:muscle_forge/services/recognition_service.dart';
import 'package:muscle_forge/services/reminder_planner.dart';

final foods = [
  for (final (i, f) in seedFoodList.indexed)
    Food(
      id: i + 1,
      name: f.name,
      category: f.category,
      per100g: Nutrients(f.kcal, f.protein, f.carbs, f.fat),
      spread: f.spread,
      oilStep: f.oil,
      aka: f.aka,
      quality: FoodQuality.typical,
    ),
];

void main() {
  group('nutrition', () {
    test('scales per 100 g', () {
      final n = const Nutrients(283, 18, 3.3, 22).forGrams(150);
      expect(n.calories, closeTo(424.5, 0.01));
      expect(n.protein, 27);
    });

    test('remaining never goes negative and over is separate', () {
      expect(NutritionService.remaining(2600, 2720), 0);
      expect(NutritionService.over(2600, 2720), 120);
      expect(NutritionService.over(2600, 100), 0);
    });

    test('recipe values depend on cooked weight', () {
      final r = NutritionService.recipePer100g(const [Nutrients(691, 46, 120, 3), Nutrients(273, 3, 18, 21)], 765);
      expect(r.calories, closeTo(126, 0.1));
      expect(() => NutritionService.recipePer100g(const [], 0), throwsArgumentError);
    });

    test('suggestions follow the goal and stay consistent', () {
      final gain = NutritionService.suggest(Goal.muscleGain, 65)!.target;
      expect((gain.calories, gain.protein), (2600, 130));
      for (final g in [Goal.muscleGain, Goal.maintain, Goal.fatLoss]) {
        for (final kg in [40.0, 65.0, 120.0]) {
          final t = NutritionService.suggest(g, kg)!.target;
          expect(NutritionService.macrosConflict(t), isFalse, reason: '$g $kg');
          expect(t.calories, greaterThanOrEqualTo(1500));
        }
      }
    });

    test('no suggestion for custom goals, minors or impossible weights', () {
      final now = DateTime(2026, 12, 29);
      expect(NutritionService.suggest(Goal.custom, 65), isNull);
      expect(NutritionService.suggest(Goal.muscleGain, 65, birthYear: 2010, now: now), isNull);
      expect(NutritionService.suggest(Goal.muscleGain, 65, birthYear: 1998, now: now), isNotNull);
      expect(NutritionService.suggest(Goal.muscleGain, 5), isNull);
    });
  });

  group('analytics', () {
    DaySummary day(int d, double k, double p, DayState s) =>
        DaySummary(DateTime(2026, 12, d), Nutrients(k, p, 0, 0), s);
    final week = [
      day(21, 2480, 118, DayState.complete),
      day(22, 2610, 132, DayState.complete),
      day(23, 0, 0, DayState.none),
      day(24, 2290, 109, DayState.complete),
      day(25, 2720, 141, DayState.complete),
      day(26, 2550, 127, DayState.complete),
      day(27, 1890, 84, DayState.partial),
    ];
    final targets = {for (final d in week) d.day: const Nutrients(2600, 130, 340, 80)};

    test('averages skip partial and missing days', () {
      final s = analyse(week, targets);
      expect(s.completeDays, 5);
      expect(s.average!.calories, closeTo(2530, 0.01));
      expect(s.average!.protein, closeTo(125.4, 0.01));
      expect((s.calorieGoalDays, s.proteinGoalDays), (4, 2));
      expect((s.highest!.day.day, s.lowest!.day.day), (25, 24));
    });

    test('no complete days gives no average rather than zero', () {
      expect(analyse(week.where((d) => d.state != DayState.complete).toList(), targets).average, isNull);
    });
  });

  group('Indian food search', () {
    List<String> names(String q) => searchFoods(q, foods).map((f) => f.name).toList();

    test('finds other names and near spellings', () {
      for (final (q, want) in [
        ('biriyani', 'Biryani, chicken'),
        ('birayni', 'Biryani, chicken'),
        ('pulav', 'Pulao, vegetable'),
        ('egg dosa', 'Egg dosa'),
        ('anda dosa', 'Egg dosa'),
        ('idly', 'Idli'),
        ('poori', 'Puri'),
        ('roti', 'Chapati'),
        ('golgappa', 'Pani puri'),
        ('panner tikka', 'Paneer tikka'),
        ('chicken biryani', 'Biryani, chicken'),
      ]) {
        expect(names(q).take(6), contains(want), reason: q);
      }
      final both = names('birayni pulav');
      expect(both.any((n) => n.startsWith('Pulao')), isTrue);
      expect(both.any((n) => n.startsWith('Biryani')), isTrue);
    });

    test('exact names come first and nonsense finds nothing', () {
      expect(names('paneer').first, 'Paneer');
      expect(names('egg dosa').first, 'Egg dosa');
      expect(names('dosa'), hasLength(greaterThan(8)));
      expect(names('xyzzy'), isEmpty);
      expect(editDistance('birayni', 'biryani'), 1);
    });
  });

  group('calorie range', () {
    final biryani = foods.firstWhere((f) => f.name == 'Biryani, chicken');

    test('weighing narrows the range and it always contains the estimate', () {
      double width(PortionSource s) {
        final r = CalorieRange.forFood(biryani, 500, s, Cooking.usual);
        expect(r.low, lessThan(500));
        expect(r.high, greaterThan(500));
        return r.high - r.low;
      }

      expect(width(PortionSource.weighed), lessThan(width(PortionSource.ownUnit)));
      expect(width(PortionSource.ownUnit), lessThan(width(PortionSource.typicalUnit)));
      expect(width(PortionSource.typicalUnit), lessThan(width(PortionSource.photo)));
    });

    test('oil changes fat and calories only, and can be undone', () {
      final rich = biryani.per100gFor(Cooking.rich), light = biryani.per100gFor(Cooking.light);
      expect(rich.calories - biryani.per100g.calories, closeTo(biryani.oilStep * 1.5 * 9, 1e-9));
      expect(light.calories, lessThan(biryani.per100g.calories));
      expect(rich.protein, biryani.per100g.protein);
      final back = Food.withoutCooking(rich, biryani.oilStep, Cooking.rich);
      expect(back.calories, closeTo(biryani.per100g.calories, 1e-9));
    });
  });

  group('calorie check', () {
    final from = DateTime(2026, 12);
    CalorieCheck check({double perWeek = 0.2, Goal goal = Goal.muscleGain, double target = 2600, int logged = 20, int weighs = 4}) =>
        CalorieCheck.of(
          days: [
            for (var i = 0; i < 28; i++)
              DaySummary(addDays(from, i), const Nutrients(2500, 120, 300, 80), i < logged ? DayState.complete : DayState.none),
          ],
          weights: [
            for (var i = weighs - 1; i >= 0; i--) WeightLog(kg: 65 + perWeek * i, day: addDays(from, i * 7)),
          ],
          goal: goal,
          target: target,
        );

    test('finds the trend and the steady level', () {
      final c = check();
      expect(c.kgPerWeek, closeTo(0.2, 1e-6));
      expect(c.balance, closeTo(2500 - 220, 0.01));
      expect((c.verdict, c.change), (CheckVerdict.onTrack, 0));
    });

    test('steps up or down by goal', () {
      expect(check(perWeek: 0).change, 150);
      expect(check(perWeek: 0.8).change, -150);
      expect(check(perWeek: 0, goal: Goal.fatLoss).change, -150);
      expect(check(perWeek: -0.9, goal: Goal.fatLoss).change, 150);
      expect(check(perWeek: 0.3, goal: Goal.custom).change, 0);
    });

    test('never goes below the floor or guesses from little data', () {
      expect(check(perWeek: 0, goal: Goal.fatLoss, target: 1550).change, -50);
      expect(check(perWeek: 0, goal: Goal.fatLoss, target: 1500).change, 0);
      expect(check(logged: 13).verdict, CheckVerdict.needMoreData);
      expect(check(weighs: 3).verdict, CheckVerdict.needMoreData);
    });

    test('adjusting keeps protein', () {
      final t = CalorieCheck.adjust(const Nutrients(2600, 130, 340, 80), 150);
      expect((t.calories, t.protein, t.carbs), (2750, 130, 377.5));
      expect(NutritionService.macrosConflict(t), isFalse);
    });
  });

  group('voice parser', () {
    test('reads the example sentence', () {
      final r = parseMeal('Two chapatis, one bowl dal and 150 grams paneer.');
      expect(r.map((x) => (x.name, x.quantity, x.unit)), [
        ('chapati', 2, null),
        ('dal', 1, 'bowl'),
        ('paneer', 150, 'g'),
      ]);
    });

    test('never invents an amount', () {
      final r = parseMeal('some rice').single;
      expect((r.quantity, r.unit), (null, null));
    });

    test('understands Hindi words and joined units', () {
      expect(parseMeal('do roti aur ek katori dal').map((x) => (x.name, x.quantity, x.unit)), [
        ('chapati', 2, null),
        ('dal', 1, 'katori'),
      ]);
      expect(parseMeal('दो रोटी और 100g पनीर').map((x) => (x.name, x.quantity)), [
        ('chapati', 2),
        ('paneer', 100),
      ]);
    });

    test('handles compound numbers, decimals and larger units', () {
      expect(parseMeal('two hundred grams rice').single.quantity, 200);
      expect(parseMeal('twenty five almonds').single.quantity, 25);
      expect(parseMeal('half bowl curd').single.quantity, 0.5);
      expect(parseMeal('1.5 kg potato').single.quantity, 1500);
      expect(parseMeal('0.5 litre milk').single, isA<ParsedFood>().having((p) => p.unit, 'unit', 'ml'));
    });

    test('asks when several foods match', () {
      expect(matchFoods('dal', foods).length, greaterThan(1));
      expect(matchFoods('paneer', foods).single.name, 'Paneer');
      expect(matchFoods('chapati', foods).single.name, 'Chapati');
      expect(matchFoods('pizza', foods), isEmpty);
      expect(matchFoods('egg dosa', foods).single.name, 'Egg dosa');
      expect(parseMeal('one plate chicken biriyani').single.unit, 'plate');
    });

    test('empty and noisy text is safe', () {
      expect(parseMeal(''), isEmpty);
      expect(parseMeal(', , and . 5'), isEmpty);
    });
  });

  group('reminders', () {
    Map<String, ReminderSetting> on(Map<String, String> t) => {
      for (final e in t.entries) e.key: ReminderSetting(e.key, true, e.value),
    };
    List<PlannedReminder> plan({
      DateTime? now,
      bool enabled = true,
      Map<String, String> times = const {'dinner': '20:45', 'protein': '19:30'},
      Set<MealType> logged = const {},
      double left = 52,
    }) => planReminders(
      now: now ?? DateTime(2026, 12, 28, 18),
      enabled: enabled,
      settings: on(times),
      quietStart: '22:00',
      quietEnd: '07:00',
      loggedToday: logged,
      proteinRemaining: left,
    );
    Iterable<PlannedReminder> today(List<PlannedReminder> p) => p.where((r) => r.at.day == 28);

    test('today shows what is left', () {
      expect(today(plan(left: 51.2)).map((r) => r.title), contains('52 g of protein to go'));
    });

    test('nothing after a target is reached or a meal is logged', () {
      expect(today(plan(left: 0, logged: {MealType.dinner})), isEmpty);
      expect(plan(left: 0, logged: {MealType.dinner}), isNotEmpty, reason: 'tomorrow still planned');
    });

    test('off means nothing', () => expect(plan(enabled: false), isEmpty));

    test('past times and quiet hours are skipped', () {
      expect(today(plan(now: DateTime(2026, 12, 28, 21))), isEmpty);
      expect(plan(times: const {'dinner': '23:10', 'breakfast': '06:30'}), isEmpty);
      expect(inQuietHours(minutesOf('07:00'), minutesOf('22:00'), minutesOf('07:00')), isFalse);
    });

    test('IDs are unique across a month end', () {
      final p = plan(
        now: DateTime(2026, 12, 29, 1),
        times: const {'breakfast': '08:30', 'lunch': '13:30', 'snack': '17:30', 'dinner': '20:45', 'protein': '19:30'},
      );
      expect(p.length, 35);
      expect(p.map((r) => r.id).toSet().length, 35);
    });
  });

  group('photo service', () {
    test('reads a reply and sends the draft ID', () async {
      late http.BaseRequest sent;
      final s = HttpRecognitionService(
        'https://example.test',
        MockClient((r) async {
          sent = r;
          return http.Response(
            jsonEncode({
              'items': [
                {'label': 'Rajma', 'grams': 180, 'grams_low': 140, 'grams_high': 230, 'confidence': 0.62},
              ],
            }),
            200,
          );
        }),
      );
      final r = await s.recognise(Uint8List.fromList([1, 2, 3]), 'draft');
      expect((r.single.label, r.single.level), ('Rajma', 2));
      expect(sent.headers['Idempotency-Key'], 'draft');
    });

    test('bad replies become a clear error', () async {
      for (final res in [http.Response('nope', 200), http.Response('', 503)]) {
        final s = HttpRecognitionService('https://example.test', MockClient((_) async => res));
        expect(s.recognise(Uint8List(0), 'x'), throwsA(isA<RecognitionException>()));
      }
      expect(HttpRecognitionService('').isConfigured, isFalse);
      expect(HttpRecognitionService('http://example.test').isConfigured, isFalse);
    });

    test('photo metadata is removed and the picture kept', () {
      final jpeg = Uint8List.fromList([
        0xFF, 0xD8, 0xFF, 0xE1, 0, 6, 71, 80, 83, 33, 0xFF, 0xDB, 0, 3, 9, 0xFF, 0xDA, 0, 2, 7, 7, 0xFF, 0xD9, //
      ]);
      expect(stripJpegMetadata(jpeg), [
        0xFF, 0xD8, 0xFF, 0xDB, 0, 3, 9, 0xFF, 0xDA, 0, 2, 7, 7, 0xFF, 0xD9, //
      ]);
    });
  });

  test('formatting', () {
    expect([whole(985), whole(1615.4), whole(1234567), whole(-1200)], ['985', '1,615', '1,234,567', '-1,200']);
    expect([trim1(2), trim1(2.25), parseNumber('72,5'), parseNumber('x')], ['2', '2.3', 72.5, null]);
    expect(dayKey(addDays(DateTime(2026, 12, 31), 1)), '2027-01-01');
    expect(startOfWeek(DateTime(2027, 1, 3)), DateTime(2026, 12, 28));
  });

  test('portions read naturally', () {
    expect(portionText(2, 'piece', 80), '2 pieces, 80 g');
    expect(portionText(1, 'bowl', 200), '1 bowl, 200 g');
    expect(portionText(2, 'glass', 500), '2 glasses, 500 g');
    expect(portionText(150, 'g', 150), '150 g');
  });

  test('CSV cells are quoted and cannot run as formulas', () {
    expect(csvCell('Dal, toor'), '"Dal, toor"');
    expect(csvCell('=1+1'), "'=1+1");
    expect(csvCell('5" roll'), '"5"" roll"');
    expect(csvCell(null), '');
  });
}
