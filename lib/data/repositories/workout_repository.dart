import 'package:sqflite/sqflite.dart';

import '../../core/dates.dart';
import '../../models/workout.dart';

class WorkoutRepository {
  final Database _db;
  final void Function() _changed;
  WorkoutRepository(this._db, this._changed);

  /// Oldest first.
  Future<List<CompletedWorkout>> all() async {
    final r = await _db.query('workout_logs', orderBy: 'completed_at, id');
    return [
      for (final w in r)
        CompletedWorkout(
          clientId: w['client_id'] as String,
          sessionId: w['session_id'] as String,
          week: w['program_week'] as int,
          completedAt: DateTime.parse(w['completed_at'] as String).toLocal(),
          durationMinutes: w['duration_minutes'] as int,
          setsCompleted: w['sets_completed'] as int,
        ),
    ];
  }

  Future<void> add(CompletedWorkout w) async {
    await _db.insert('workout_logs', {
      'client_id': w.clientId,
      'user_id': 1,
      'session_id': w.sessionId,
      'program_week': w.week,
      'completed_at': w.completedAt.toUtc().toIso8601String(),
      'local_date': dayKey(w.completedAt),
      'duration_minutes': w.durationMinutes,
      'sets_completed': w.setsCompleted,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    _changed();
  }
}
