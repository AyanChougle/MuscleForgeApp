import 'package:sqflite/sqflite.dart';

import '../../core/dates.dart';
import '../../core/ids.dart';
import '../../models/food_log.dart';
import '../../services/nutrition_service.dart';

class LogRepository {
  final Database _db;
  final void Function() _changed;
  LogRepository(this._db, this._changed);

  Future<List<FoodLog>> forDay(DateTime day) async {
    final r = await _db.query(
      'food_logs',
      where: 'local_date = ?',
      whereArgs: [dayKey(day)],
      orderBy: 'logged_at, id',
    );
    return r.map(FoodLog.fromRow).toList();
  }

  /// Saves entries together. A repeated client ID is ignored, so a retry or
  /// double tap cannot store the same entry twice.
  Future<void> addAll(Iterable<FoodLog> logs) async {
    await _db.transaction((tx) async {
      for (final l in logs) {
        await tx.insert('food_logs', l.toRow(), conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    });
    _changed();
  }

  Future<void> add(FoodLog l) => addAll([l]);

  Future<void> update(FoodLog l) async {
    await _db.update('food_logs', l.toRow(), where: 'id = ?', whereArgs: [l.id]);
    _changed();
  }

  Future<void> move(int id, MealType meal) async {
    await _db.update('food_logs', {'meal_type': meal.name}, where: 'id = ?', whereArgs: [id]);
    _changed();
  }

  Future<void> delete(int id) async {
    await _db.delete('food_logs', where: 'id = ?', whereArgs: [id]);
    _changed();
  }

  /// Copies one meal to another day and returns how many entries were copied.
  Future<int> copyMeal(DateTime from, MealType meal, DateTime to, MealType toMeal) async {
    final source = (await forDay(from)).where((l) => l.meal == meal).toList();
    final now = DateTime.now();
    await addAll([
      for (final l in source)
        FoodLog(
          clientId: newId(),
          foodId: l.foodId,
          name: l.name,
          quantity: l.quantity,
          unit: l.unit,
          grams: l.grams,
          nutrients: l.nutrients,
          meal: toMeal,
          day: to,
          loggedAt: now,
          method: InputMethod.copy,
          status: l.status,
          confidence: l.confidence,
        ),
    ]);
    return source.length;
  }

  Future<void> setComplete(DateTime day, bool complete) async {
    if (complete) {
      await _db.insert('day_status', {
        'user_id': 1,
        'local_date': dayKey(day),
        'status': 'complete',
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } else {
      await _db.delete('day_status', where: 'local_date = ?', whereArgs: [dayKey(day)]);
    }
    _changed();
  }

  /// One summary per calendar day, oldest first. Days without entries are
  /// [DayState.none], which is never the same as zero intake.
  Future<List<DaySummary>> summaries(DateTime from, DateTime to) async {
    final rows = await _db.rawQuery(
      '''SELECT l.local_date d, sum(l.calories) k, sum(l.protein) p, sum(l.carbs) c,
           sum(l.fat) f, max(s.status = 'complete') done
         FROM food_logs l LEFT JOIN day_status s
           ON s.user_id = l.user_id AND s.local_date = l.local_date
         WHERE l.local_date BETWEEN ? AND ? GROUP BY l.local_date''',
      [dayKey(from), dayKey(to)],
    );
    final byDay = {for (final r in rows) r['d'] as String: r};
    final out = <DaySummary>[];
    for (var d = dateOnly(from); !d.isAfter(dateOnly(to)); d = addDays(d, 1)) {
      final r = byDay[dayKey(d)];
      out.add(
        r == null
            ? DaySummary(d, Nutrients.zero, DayState.none)
            : DaySummary(
                d,
                Nutrients(
                  (r['k'] as num).toDouble(),
                  (r['p'] as num).toDouble(),
                  (r['c'] as num).toDouble(),
                  (r['f'] as num).toDouble(),
                ),
                r['done'] == 1 ? DayState.complete : DayState.partial,
              ),
      );
    }
    return out;
  }

  /// Latest entry for each food, newest first.
  Future<List<FoodLog>> recent({int limit = 8}) async {
    final r = await _db.rawQuery(
      '''SELECT * FROM food_logs WHERE id IN (
           SELECT max(id) FROM food_logs WHERE food_id IS NOT NULL GROUP BY food_id)
         ORDER BY id DESC LIMIT ?''',
      [limit],
    );
    return r.map(FoodLog.fromRow).toList();
  }

  /// Foods logged at least three times, most frequent first.
  Future<List<FoodLog>> frequent({int limit = 6}) async {
    final r = await _db.rawQuery(
      '''SELECT l.* FROM food_logs l JOIN (
           SELECT max(id) id, count(*) n FROM food_logs WHERE food_id IS NOT NULL
           GROUP BY food_id HAVING n >= 3) t ON t.id = l.id
         ORDER BY t.n DESC, l.id DESC LIMIT ?''',
      [limit],
    );
    return r.map(FoodLog.fromRow).toList();
  }

  // Unconfirmed photo results live apart from food_logs, so they never count.

  Future<List<Map<String, Object?>>> drafts() =>
      _db.query('recognition_drafts', orderBy: 'created_at DESC');

  Future<void> saveDraft(String id, {required String state, String? photo, String? items}) async {
    await _db.insert('recognition_drafts', {
      'id': id,
      'kind': 'photo',
      'state': state,
      'photo_path': photo,
      'items_json': items,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _changed();
  }

  Future<void> deleteDraft(String id) async {
    await _db.delete('recognition_drafts', where: 'id = ?', whereArgs: [id]);
    _changed();
  }
}
