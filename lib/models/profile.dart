import '../services/nutrition_service.dart';

class Profile {
  final String name;
  final int? birthYear;
  final double? heightCm, goalWeightKg;
  final Goal goal;
  final bool addExerciseCalories;
  const Profile({
    required this.name,
    this.birthYear,
    this.heightCm,
    this.goalWeightKg,
    this.goal = Goal.muscleGain,
    this.addExerciseCalories = false,
  });

  factory Profile.fromRow(Map<String, Object?> r) => Profile(
    name: r['name'] as String,
    birthYear: r['birth_year'] as int?,
    heightCm: (r['height_cm'] as num?)?.toDouble(),
    goalWeightKg: (r['goal_weight_kg'] as num?)?.toDouble(),
    goal: Goal.of(r['goal'] as String?),
    addExerciseCalories: r['add_exercise_calories'] == 1,
  );

  Map<String, Object?> toRow() => {
    'name': name,
    'birth_year': birthYear,
    'height_cm': heightCm,
    'goal_weight_kg': goalWeightKg,
    'goal': goal.key,
    'add_exercise_calories': addExerciseCalories ? 1 : 0,
  };

  String get initials {
    final p = name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (p.isEmpty) return '?';
    return (p.length == 1 ? p[0][0] : p.first[0] + p.last[0]).toUpperCase();
  }
}

class WeightLog {
  final int? id;
  final double kg;
  final String unit;
  final DateTime day;
  final String? note;
  const WeightLog({this.id, required this.kg, this.unit = 'kg', required this.day, this.note});

  static const lbPerKg = 2.2046226218;
  double get shown => unit == 'lb' ? kg * lbPerKg : kg;
}

class ReminderSetting {
  final String type;
  final bool enabled;
  final String time;
  const ReminderSetting(this.type, this.enabled, this.time);
}
