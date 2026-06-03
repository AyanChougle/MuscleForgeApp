// lib/models/exercise.dart

enum Difficulty { beginner, intermediate, advanced }
enum MuscleGroup { chest, back, shoulders, arms, core, legs, fullBody }
enum Equipment { none, resistanceBand, dumbbells, chair }

class ExerciseStep {
  final String instruction;
  final String? tip;

  const ExerciseStep({required this.instruction, this.tip});
}

class Exercise {
  final String id;
  final String name;
  final String emoji;
  final MuscleGroup muscleGroup;
  final Difficulty difficulty;
  final List<Equipment> equipment;
  final String whyItWorks;
  final List<ExerciseStep> steps;
  final List<String> commonMistakes;
  final String? progression; // what to do when this gets easy
  final int? sets;
  final String reps; // e.g. "8-12" or "30 sec"
  final int restSeconds;

  const Exercise({
    required this.id,
    required this.name,
    required this.emoji,
    required this.muscleGroup,
    required this.difficulty,
    required this.equipment,
    required this.whyItWorks,
    required this.steps,
    required this.commonMistakes,
    this.progression,
    this.sets = 3,
    required this.reps,
    this.restSeconds = 60,
  });

  String get difficultyLabel =>
      difficulty.name[0].toUpperCase() + difficulty.name.substring(1);

  String get muscleGroupLabel {
    switch (muscleGroup) {
      case MuscleGroup.chest: return 'Chest';
      case MuscleGroup.back: return 'Back';
      case MuscleGroup.shoulders: return 'Shoulders';
      case MuscleGroup.arms: return 'Arms';
      case MuscleGroup.core: return 'Core';
      case MuscleGroup.legs: return 'Legs';
      case MuscleGroup.fullBody: return 'Full Body';
    }
  }
}
