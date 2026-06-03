// lib/models/app_state.dart
import 'package:flutter/foundation.dart';
import '../models/workout.dart';

class AppState extends ChangeNotifier {
  int _currentWeek = 1;
  int _totalWorkoutsCompleted = 0;
  final List<CompletedWorkout> _completedWorkouts = [];
  double _weightKg = 65.0;
  String _userName = 'Athlete';

  int get currentWeek => _currentWeek;
  int get totalWorkoutsCompleted => _totalWorkoutsCompleted;
  List<CompletedWorkout> get completedWorkouts => _completedWorkouts;
  double get weightKg => _weightKg;
  String get userName => _userName;

  // Protein target: 2g per kg bodyweight
  double get dailyProteinTarget => _weightKg * 2.0;
  // Calorie target: 40 cal per kg + 500 surplus
  double get dailyCalorieTarget => _weightKg * 40 + 500;

  void completeWorkout(String sessionId, int durationMinutes) {
    _completedWorkouts.add(CompletedWorkout(
      sessionId: sessionId,
      completedAt: DateTime.now(),
      durationMinutes: durationMinutes,
    ));
    _totalWorkoutsCompleted++;

    // Auto-advance week every 3 completed workouts (simplified)
    if (_totalWorkoutsCompleted % 3 == 0 && _currentWeek < 12) {
      _currentWeek++;
    }

    notifyListeners();
  }

  void updateWeight(double kg) {
    _weightKg = kg;
    notifyListeners();
  }

  void updateName(String name) {
    _userName = name;
    notifyListeners();
  }

  bool isWorkoutCompleted(String sessionId) {
    return _completedWorkouts.any((w) => w.sessionId == sessionId);
  }

  int get workoutsThisWeek {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    return _completedWorkouts
        .where((w) => w.completedAt.isAfter(weekStart))
        .length;
  }

  String get currentPhase {
    if (_currentWeek <= 4) return 'Foundation';
    if (_currentWeek <= 8) return 'Build';
    return 'Intensify';
  }

  double get overallProgressPercent => (_currentWeek - 1) / 12;
}
