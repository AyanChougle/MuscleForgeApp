import 'package:flutter/material.dart';

import '../data/exercise_data.dart';
import '../models/exercise.dart';
import '../widgets/common.dart';
import 'exercise_detail_screen.dart';

class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  MuscleGroup? _group;

  @override
  Widget build(BuildContext context) {
    final shown = exerciseLibrary.where((e) => _group == null || e.muscleGroup == _group);
    final groups = {for (final e in exerciseLibrary) e.muscleGroup: e.muscleGroupLabel};
    return Scaffold(
      appBar: AppBar(title: const Text('Exercise library')),
      body: PageBody(
        children: [
          ChoicePills<MuscleGroup?>(
            choices: [
              const Choice(null, 'All'),
              for (final g in groups.entries) Choice(g.key, g.value),
            ],
            selected: _group,
            onChanged: (g) => setState(() => _group = g),
          ),
          RowCard(
            children: [
              for (final e in shown)
                InfoRow(
                  leading: ExcludeSemantics(
                    child: Text(e.emoji, style: const TextStyle(fontSize: 26)),
                  ),
                  title: e.name,
                  subtitle:
                      '${e.muscleGroupLabel}, ${e.difficultyLabel.toLowerCase()}. '
                      '${e.sets ?? 3} sets of ${e.reps}, rest ${e.restSeconds} s',
                  onTap: () => open<void>(context, ExerciseDetailScreen(exercise: e)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
