// lib/models/workout.dart

class WorkoutSession {
  final String id;
  final String name;
  final String focus;
  final int week;
  final int day;
  final List<String> exerciseIds; // references to Exercise.id
  final int estimatedMinutes;

  /// Sets for every exercise this session; null uses each exercise's own.
  final int? sets;

  const WorkoutSession({
    required this.id,
    required this.name,
    required this.focus,
    required this.week,
    required this.day,
    required this.exerciseIds,
    required this.estimatedMinutes,
    this.sets,
  });
}

class WeeklyProgram {
  final int weekNumber;
  final String phase; // Foundation, Build, Intensify
  final String phaseDescription;
  final List<WorkoutSession> sessions;

  const WeeklyProgram({
    required this.weekNumber,
    required this.phase,
    required this.phaseDescription,
    required this.sessions,
  });
}

class CompletedWorkout {
  /// Created when the workout starts, so finishing twice stores it once.
  final String clientId;
  final String sessionId;
  final int week;
  final DateTime completedAt;
  final int durationMinutes;
  final int setsCompleted;

  const CompletedWorkout({
    required this.clientId,
    required this.sessionId,
    required this.week,
    required this.completedAt,
    required this.durationMinutes,
    required this.setsCompleted,
  });
}
