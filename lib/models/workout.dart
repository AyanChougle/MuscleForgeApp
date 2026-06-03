// lib/models/workout.dart

class WorkoutSession {
  final String id;
  final String name;
  final String focus;
  final int week;
  final int day;
  final List<String> exerciseIds; // references to Exercise.id
  final int estimatedMinutes;

  const WorkoutSession({
    required this.id,
    required this.name,
    required this.focus,
    required this.week,
    required this.day,
    required this.exerciseIds,
    required this.estimatedMinutes,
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
  final String sessionId;
  final DateTime completedAt;
  final int durationMinutes;

  const CompletedWorkout({
    required this.sessionId,
    required this.completedAt,
    required this.durationMinutes,
  });
}
