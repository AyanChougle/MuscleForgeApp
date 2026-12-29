import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/workout_data.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class ProgrammeView extends StatelessWidget {
  const ProgrammeView({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    Widget week(int w) {
      final done = w <= s.weeksCompleted, now = !s.programmeComplete && w == s.currentWeek;
      return Semantics(
        label: 'Week $w, ${done ? 'complete' : (now ? 'current' : 'to come')}',
        excludeSemantics: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done ? AppTheme.lime : (now ? AppTheme.card : AppTheme.divider),
            border: now ? Border.all(width: 2) : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text('$w', style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Panel(
          children: [
            Reading(
              label: s.programmeComplete ? 'All phases' : '${s.currentPhase} phase',
              value: s.programmeComplete ? 'Complete' : 'Week ${s.currentWeek}',
              unit: s.programmeComplete ? '' : 'of $programLength',
              right:
                  '${s.totalWorkoutsCompleted} ${s.totalWorkoutsCompleted == 1 ? 'workout' : 'workouts'} done',
            ),
          ],
        ),
        AppCard(
          spacing: 6,
          children: [
            for (final start in const [1, 7])
              Row(
                spacing: 6,
                children: [for (var w = start; w < start + 6; w++) Expanded(child: week(w))],
              ),
            const Note('Weeks 1 to 4 Foundation, 5 to 8 Build, 9 to 12 Intensify.'),
          ],
        ),
        Text(s.currentProgram.phaseDescription),
        const SectionTitle('Milestones'),
        RowCard(
          children: [
            for (final m in progressionMilestones)
              InfoRow(
                title: 'Week ${m['week']}, ${m['title']}',
                subtitle: m['milestone'] as String,
                leading: Icon(
                  s.weeksCompleted >= (m['week'] as int) ? Icons.check_circle : Icons.circle_outlined,
                  semanticLabel: s.weeksCompleted >= (m['week'] as int) ? 'Reached' : 'Not reached',
                ),
              ),
          ],
        ),
        if (writtenWeeks.length < programLength)
          Note(
            'Weeks ${writtenWeeks.length + 1} to $programLength repeat the week ${writtenWeeks.length} sessions for now.',
          ),
      ],
    );
  }
}
