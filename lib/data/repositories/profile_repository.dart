import 'package:sqflite/sqflite.dart';

import '../../core/dates.dart';
import '../../models/profile.dart';
import '../../services/nutrition_service.dart';

class ProfileRepository {
  final Database _db;
  final void Function() _changed;
  ProfileRepository(this._db, this._changed);

  Future<Profile?> load() async {
    final r = await _db.query('users', where: 'id = 1');
    return r.isEmpty ? null : Profile.fromRow(r.first);
  }

  Future<void> save(Profile p) async {
    final n = await _db.update('users', p.toRow(), where: 'id = 1');
    if (n == 0) {
      await _db.insert('users', {
        'id': 1,
        ...p.toRow(),
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
    }
    _changed();
  }

  /// First-run setup, saved as a whole or not at all.
  Future<void> setUp(Profile p, double weightKg, String unit, Nutrients target, bool accepted) async {
    final now = DateTime.now();
    await _db.transaction((tx) async {
      await tx.insert('users', {
        'id': 1,
        ...p.toRow(),
        'created_at': now.toUtc().toIso8601String(),
      });
      await tx.insert('weight_logs', {
        'user_id': 1,
        'weight_kg': weightKg,
        'unit': unit,
        'recorded_at': dayKey(now),
      });
      await tx.insert('nutrition_targets', _targetRow(target, now, accepted));
    });
    _changed();
  }

  Map<String, Object?> _targetRow(Nutrients t, DateTime from, bool accepted) => {
    'user_id': 1,
    'calories': t.calories,
    'protein': t.protein,
    'carbohydrates': t.carbs,
    'fat': t.fat,
    'origin': accepted ? 'accepted_suggestion' : 'manual',
    'effective_date': dayKey(from),
  };

  /// The target that applied on [day]. Earlier days keep their old target.
  Future<Nutrients> targetFor(DateTime day) async => (await targetsFor([day])).values.first;

  Future<Map<DateTime, Nutrients>> targetsFor(Iterable<DateTime> days) async {
    final rows = await _db.query('nutrition_targets', orderBy: 'effective_date');
    Nutrients of(Map<String, Object?> r) => Nutrients(
      (r['calories'] as num).toDouble(),
      (r['protein'] as num).toDouble(),
      (r['carbohydrates'] as num).toDouble(),
      (r['fat'] as num).toDouble(),
    );
    if (rows.isEmpty) throw StateError('No nutrition target has been set');
    return {
      for (final d in days)
        d: of(
          rows.lastWhere(
            (r) => (r['effective_date'] as String).compareTo(dayKey(d)) <= 0,
            orElse: () => rows.first,
          ),
        ),
    };
  }

  Future<void> saveTarget(Nutrients t, {required bool accepted, DateTime? from}) async {
    await _db.insert(
      'nutrition_targets',
      _targetRow(t, from ?? DateTime.now(), accepted),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _changed();
  }

  /// Newest first.
  Future<List<WeightLog>> weights() async {
    final r = await _db.query('weight_logs', orderBy: 'recorded_at DESC, id DESC');
    return [
      for (final w in r)
        WeightLog(
          id: w['id'] as int,
          kg: (w['weight_kg'] as num).toDouble(),
          unit: w['unit'] as String,
          day: parseDay(w['recorded_at'] as String),
          note: w['note'] as String?,
        ),
    ];
  }

  /// Saving a weight never changes nutrition targets.
  Future<void> saveWeight(WeightLog w) async {
    final row = {
      'user_id': 1,
      'weight_kg': w.kg,
      'unit': w.unit,
      'recorded_at': dayKey(w.day),
      'note': w.note,
    };
    if (w.id == null) {
      await _db.insert('weight_logs', row);
    } else {
      await _db.update('weight_logs', row, where: 'id = ?', whereArgs: [w.id]);
    }
    _changed();
  }

  Future<void> deleteWeight(int id) async {
    await _db.delete('weight_logs', where: 'id = ?', whereArgs: [id]);
    _changed();
  }

  static const defaultReminders = {
    'breakfast': '08:30',
    'lunch': '13:30',
    'snack': '17:30',
    'dinner': '20:45',
    'protein': '19:30',
  };

  /// Everything is off until the user turns it on.
  Future<Map<String, ReminderSetting>> reminders() async {
    final r = await _db.query('reminder_settings');
    final saved = {
      for (final s in r)
        s['reminder_type'] as String: ReminderSetting(
          s['reminder_type'] as String,
          s['enabled'] == 1,
          s['scheduled_time'] as String,
        ),
    };
    return {
      for (final e in defaultReminders.entries)
        e.key: saved[e.key] ?? ReminderSetting(e.key, false, e.value),
    };
  }

  Future<void> saveReminder(ReminderSetting s) async {
    await _db.insert('reminder_settings', {
      'user_id': 1,
      'reminder_type': s.type,
      'enabled': s.enabled ? 1 : 0,
      'scheduled_time': s.time,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _changed();
  }

  Future<Map<String, String>> settings() async => {
    for (final r in await _db.query('app_settings')) r['key'] as String: r['value'] as String,
  };

  Future<void> setSetting(String key, String value) async {
    await _db.insert('app_settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _changed();
  }
}

/// Food categories hidden from search by the user's diet choice.
Set<String> hiddenCategoriesFor(String? diet) => switch (diet) {
  'vegetarian' => {'Meat and fish', 'Eggs'},
  'eggetarian' => {'Meat and fish'},
  _ => const {},
};
