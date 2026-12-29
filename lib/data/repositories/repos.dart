import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import 'food_repository.dart';
import 'log_repository.dart';
import 'profile_repository.dart';
import 'workout_repository.dart';

/// All repositories over one database. Every successful write calls [changed],
/// and screens reload from the database, so no two totals can disagree.
class Repos extends ChangeNotifier {
  final Database db;
  late final foods = FoodRepository(db, changed);
  late final logs = LogRepository(db, changed);
  late final profile = ProfileRepository(db, changed);
  late final workouts = WorkoutRepository(db, changed);
  int revision = 0;

  Repos(this.db);

  void changed() {
    revision++;
    notifyListeners();
  }
}
