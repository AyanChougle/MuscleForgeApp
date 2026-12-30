import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../seed/food_seed.dart';

/// Opens the local database, which is the only source of truth.
class AppDatabase {
  static const version = 2;
  static const fileName = 'muscleforge.db';

  /// Tables in an order that satisfies foreign keys on insert.
  static const tables = [
    'users',
    'nutrition_targets',
    'foods',
    'serving_units',
    'recipes',
    'recipe_ingredients',
    'food_logs',
    'day_status',
    'recognition_drafts',
    'weight_logs',
    'reminder_settings',
    'workout_logs',
    'app_settings',
  ];

  static Future<Database> open({DatabaseFactory? factory, String? path}) async {
    final f = factory ?? databaseFactory;
    final file = path ?? p.join(await f.getDatabasesPath(), fileName);
    if (file != inMemoryDatabasePath) await _copyBeforeUpgrade(f, file);
    return f.openDatabase(
      file,
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, v) => _migrate(db, 0, v),
        onUpgrade: _migrate,
      ),
    );
  }

  static Future<void> _copyBeforeUpgrade(DatabaseFactory f, String file) async {
    if (!await File(file).exists()) return;
    final db = await f.openDatabase(file, options: OpenDatabaseOptions(readOnly: true));
    final current = await db.getVersion();
    await db.close();
    if (current > 0 && current < version) await File(file).copy('$file.v$current.bak');
  }

  /// Add a new numbered step for each version. Never edit a released step.
  static Future<void> _migrate(Database db, int from, int to) async {
    if (from < 1) await _run(db, v1);
    if (from < 2) await _run(db, _v2);
    await syncSeedFoods(db);
  }

  static Future<void> _run(Database db, List<String> statements) async {
    for (final s in statements) {
      await db.execute(s);
    }
  }

  /// Version 2: likely calorie ranges, cooking style, typical portions and
  /// other spellings.
  static const _v2 = [
    "ALTER TABLE foods ADD COLUMN spread REAL NOT NULL DEFAULT 0.1",
    "ALTER TABLE foods ADD COLUMN oil_step REAL NOT NULL DEFAULT 0",
    "ALTER TABLE foods ADD COLUMN aka TEXT NOT NULL DEFAULT ''",
    "ALTER TABLE serving_units ADD COLUMN typical INTEGER NOT NULL DEFAULT 0",
    "ALTER TABLE food_logs ADD COLUMN calories_low REAL",
    "ALTER TABLE food_logs ADD COLUMN calories_high REAL",
    "ALTER TABLE food_logs ADD COLUMN cooking TEXT NOT NULL DEFAULT 'usual'",
  ];

  @visibleForTesting
  static const v1 = [
    '''
CREATE TABLE users (
  id INTEGER PRIMARY KEY, name TEXT NOT NULL, birth_year INTEGER,
  height_cm REAL CHECK (height_cm > 0), goal TEXT NOT NULL DEFAULT 'muscle_gain'
    CHECK (goal IN ('muscle_gain','maintain','fat_loss','custom')),
  goal_weight_kg REAL CHECK (goal_weight_kg > 0),
  add_exercise_calories INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL)
''',
    '''
CREATE TABLE nutrition_targets (
  id INTEGER PRIMARY KEY, user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  calories REAL NOT NULL CHECK (calories > 0), protein REAL NOT NULL CHECK (protein >= 0),
  carbohydrates REAL NOT NULL CHECK (carbohydrates >= 0), fat REAL NOT NULL CHECK (fat >= 0),
  origin TEXT NOT NULL CHECK (origin IN ('manual','accepted_suggestion','legacy_formula')),
  effective_date TEXT NOT NULL, UNIQUE (user_id, effective_date))
''',
    '''
CREATE TABLE foods (
  id INTEGER PRIMARY KEY, name TEXT NOT NULL, category TEXT NOT NULL,
  calories_per_100g REAL NOT NULL CHECK (calories_per_100g >= 0),
  protein_per_100g REAL NOT NULL CHECK (protein_per_100g >= 0),
  carbs_per_100g REAL NOT NULL CHECK (carbs_per_100g >= 0),
  fat_per_100g REAL NOT NULL CHECK (fat_per_100g >= 0),
  source TEXT NOT NULL, source_version TEXT NOT NULL, source_ref TEXT,
  quality TEXT NOT NULL CHECK (quality IN ('database','typical_recipe','user')),
  is_favourite INTEGER NOT NULL DEFAULT 0, archived_at TEXT,
  UNIQUE (source, source_ref))
''',
    '''
CREATE INDEX idx_foods_name ON foods(name COLLATE NOCASE)
''',
    '''
CREATE TABLE serving_units (
  id INTEGER PRIMARY KEY, food_id INTEGER NOT NULL REFERENCES foods(id) ON DELETE CASCADE,
  label TEXT NOT NULL, grams REAL NOT NULL CHECK (grams > 0), UNIQUE (food_id, label))
''',
    '''
CREATE TABLE recipes (
  id INTEGER PRIMARY KEY, name TEXT NOT NULL, total_weight REAL NOT NULL CHECK (total_weight > 0),
  servings REAL NOT NULL CHECK (servings > 0), updated_at TEXT NOT NULL)
''',
    '''
CREATE TABLE recipe_ingredients (
  id INTEGER PRIMARY KEY, recipe_id INTEGER NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
  food_id INTEGER NOT NULL REFERENCES foods(id) ON DELETE RESTRICT,
  quantity_grams REAL NOT NULL CHECK (quantity_grams > 0))
''',
    '''
CREATE TABLE food_logs (
  id INTEGER PRIMARY KEY, client_id TEXT NOT NULL UNIQUE,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  food_id INTEGER REFERENCES foods(id) ON DELETE SET NULL,
  recipe_id INTEGER REFERENCES recipes(id) ON DELETE SET NULL,
  food_name_snapshot TEXT NOT NULL, quantity REAL NOT NULL CHECK (quantity > 0),
  unit TEXT NOT NULL, grams REAL CHECK (grams > 0),
  calories REAL NOT NULL CHECK (calories >= 0), protein REAL NOT NULL CHECK (protein >= 0),
  carbs REAL NOT NULL CHECK (carbs >= 0), fat REAL NOT NULL CHECK (fat >= 0),
  meal_type TEXT NOT NULL CHECK (meal_type IN ('breakfast','lunch','snack','dinner')),
  local_date TEXT NOT NULL, logged_at TEXT NOT NULL,
  input_method TEXT NOT NULL CHECK (input_method IN ('manual','voice','photo','copy')),
  estimation_status TEXT NOT NULL CHECK (estimation_status IN ('sourced','user_entered','estimate_confirmed')),
  confidence REAL CHECK (confidence BETWEEN 0 AND 1))
''',
    '''
CREATE INDEX idx_logs_day ON food_logs(user_id, local_date)
''',
    '''
CREATE TABLE day_status (
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE, local_date TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('partial','complete')), PRIMARY KEY (user_id, local_date))
''',
    '''
CREATE TABLE recognition_drafts (
  id TEXT PRIMARY KEY, kind TEXT NOT NULL CHECK (kind IN ('voice','photo')),
  state TEXT NOT NULL CHECK (state IN ('queued','ready','failed')),
  photo_path TEXT, transcript TEXT, items_json TEXT, created_at TEXT NOT NULL)
''',
    '''
CREATE TABLE weight_logs (
  id INTEGER PRIMARY KEY, user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  weight_kg REAL NOT NULL CHECK (weight_kg > 0),
  unit TEXT NOT NULL CHECK (unit IN ('kg','lb')), recorded_at TEXT NOT NULL, note TEXT)
''',
    '''
CREATE INDEX idx_weight_day ON weight_logs(user_id, recorded_at)
''',
    '''
CREATE TABLE reminder_settings (
  id INTEGER PRIMARY KEY, user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  reminder_type TEXT NOT NULL, enabled INTEGER NOT NULL DEFAULT 0, scheduled_time TEXT NOT NULL,
  quiet_hours_start TEXT, quiet_hours_end TEXT, snoozed_until TEXT, UNIQUE (user_id, reminder_type))
''',
    '''
CREATE TABLE workout_logs (
  id INTEGER PRIMARY KEY, client_id TEXT NOT NULL UNIQUE,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  session_id TEXT NOT NULL, program_week INTEGER NOT NULL, completed_at TEXT NOT NULL,
  local_date TEXT NOT NULL, duration_minutes INTEGER NOT NULL, sets_completed INTEGER NOT NULL)
''',
    '''
CREATE TABLE app_settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)
''',
  ];
}
