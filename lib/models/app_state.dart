import 'package:flutter/foundation.dart';

import '../core/dates.dart';
import '../data/repositories/repos.dart';
import '../data/workout_data.dart';
import 'profile.dart';
import 'workout.dart';

/// Programme progress and profile, always derived from saved data.
class AppState extends ChangeNotifier {
  final Repos repos;
  Profile? _profile;
  List<CompletedWorkout> _workouts = const [];

  AppState(this.repos) {
    repos.addListener(_reload);
  }

  static Future<AppState> load(Repos repos) async {
    final s = AppState(repos);
    await s.refresh();
    return s;
  }

  Future<void> refresh() async {
    _profile = await repos.profile.load();
    _workouts = await repos.workouts.all();
    notifyListeners();
  }

  void _reload() {
    refresh().catchError((Object e, StackTrace s) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: s));
    });
  }

  @override
  void dispose() {
    repos.removeListener(_reload);
    super.dispose();
  }

  Profile? get profile => _profile;
  bool get needsSetup => _profile == null;
  String get userName => _profile?.name ?? 'Athlete';

  List<CompletedWorkout> get completedWorkouts => _workouts;
  int get totalWorkoutsCompleted => _workouts.length;

  bool _weekDone(int week) =>
      twelveWeekProgram[week - 1].sessions.every((s) => isWorkoutCompleted(s.id));

  /// Weeks finished in order. A week is finished when all its sessions are.
  int get weeksCompleted {
    var w = 0;
    while (w < programLength && _weekDone(w + 1)) {
      w++;
    }
    return w;
  }

  int get currentWeek => (weeksCompleted + 1).clamp(1, programLength);
  bool get programmeComplete => weeksCompleted == programLength;
  double get overallProgressPercent => weeksCompleted / programLength;
  String get currentPhase => phaseOf(currentWeek);
  WeeklyProgram get currentProgram => twelveWeekProgram[currentWeek - 1];

  bool isWorkoutCompleted(String sessionId) => _workouts.any((w) => w.sessionId == sessionId);

  /// Next unfinished session, or null when the programme is complete.
  WorkoutSession? get nextSession {
    for (final s in currentProgram.sessions) {
      if (!isWorkoutCompleted(s.id)) return s;
    }
    return null;
  }

  int get workoutsThisWeek => workoutsInWeekOf(DateTime.now());

  int workoutsInWeekOf(DateTime now) {
    final start = startOfWeek(now);
    return _workouts.where((w) => !w.completedAt.isBefore(start)).length;
  }
}
