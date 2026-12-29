import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ExerciseDetailScreen extends StatelessWidget {
  final Exercise exercise;
  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    final e = exercise;
    const names = {
      Equipment.resistanceBand: 'Resistance band',
      Equipment.dumbbells: 'Dumbbells',
      Equipment.chair: 'Chair',
    };
    final kit = [for (final q in e.equipment) ?names[q]].join(', ');
    return Scaffold(
      appBar: AppBar(title: Text(e.name)),
      body: PageBody(
        children: [
          Panel(
            children: [
              Row(
                spacing: 16,
                children: [
                  ExcludeSemantics(child: Text(e.emoji, style: const TextStyle(fontSize: 48))),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${e.sets ?? 3} sets of ${e.reps}',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                        ),
                        Note(
                          '${e.muscleGroupLabel}, ${e.difficultyLabel.toLowerCase()}. Rest ${e.restSeconds} s.',
                          color: AppTheme.onPanelMuted,
                        ),
                        Note(kit.isEmpty ? 'No equipment' : kit, color: AppTheme.onPanelMuted),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SectionTitle('How to do it'),
          RowCard(
            children: [
              for (final (i, s) in e.steps.indexed)
                InfoRow(
                  leading: Text(
                    '${i + 1}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  title: s.instruction,
                  subtitle: s.tip,
                ),
            ],
          ),
          const SectionTitle('Common mistakes'),
          RowCard(
            children: [
              for (final m in e.commonMistakes)
                InfoRow(leading: const Icon(Icons.close, color: AppTheme.errorText), title: m),
            ],
          ),
          if (e.progression case final next?) ...[
            const SectionTitle('When it gets easy'),
            AppCard(children: [Text(next)]),
          ],
          const SectionTitle('Why it works'),
          AppCard(children: [Text(e.whyItWorks)]),
        ],
      ),
    );
  }
}
