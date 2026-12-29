import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../core/dates.dart';
import '../../core/format.dart';
import '../../data/exercise_data.dart';
import '../../data/workout_data.dart';
import '../../models/app_state.dart';
import '../../models/food_log.dart';
import '../../models/workout.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/data_view.dart';
import '../exercise_library_screen.dart';
import 'programme_view.dart';
import 'workout_session_screen.dart';

String sessionName(String id) {
  for (final w in twelveWeekProgram) {
    for (final s in w.sessions) {
      if (s.id == id) return s.name;
    }
  }
  return 'Workout';
}

class TrainingScreen extends StatelessWidget {
  const TrainingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final next = app.nextSession;
    final recent = app.completedWorkouts.reversed.take(5).toList();
    void start(WorkoutSession s) => open<void>(context, WorkoutSessionScreen(session: s));
    return Scaffold(
      appBar: AppBar(title: const Text('Training')),
      body: PageBody(
        children: [
          if (next != null)
            Panel(
              children: [
                Note('Next, week ${app.currentWeek} of $programLength', color: AppTheme.onPanelMuted),
                Text(next.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, height: 1.1)),
                Note(
                  '${next.focus}. ${next.exerciseIds.length} exercises, about ${next.estimatedMinutes} min.',
                  color: AppTheme.onPanelMuted,
                ),
                FilledButton(onPressed: () => start(next), child: const Text('Start workout')),
              ],
            )
          else
            const EmptyCard(
              title: 'Programme complete',
              message: 'You finished all 12 weeks. Repeat any session from the list below.',
            ),
          SectionTitle('This week of the programme', note: '${app.workoutsThisWeek} since Monday'),
          RowCard(
            children: [
              for (final s in app.currentProgram.sessions)
                InfoRow(
                  title: s.name,
                  subtitle: '${s.focus}, about ${s.estimatedMinutes} min',
                  leading: Icon(
                    app.isWorkoutCompleted(s.id) ? Icons.check_circle : Icons.circle_outlined,
                    semanticLabel: app.isWorkoutCompleted(s.id) ? 'Done' : 'To do',
                  ),
                  onTap: () => start(s),
                ),
            ],
          ),
          _ProteinComparison(app.completedWorkouts),
          if (recent.isNotEmpty) ...[
            const SectionTitle('Recent workouts'),
            RowCard(
              children: [
                for (final w in recent)
                  InfoRow(
                    title: sessionName(w.sessionId),
                    subtitle:
                        '${shortWeekday(w.completedAt)} ${longDate(w.completedAt)}, ${w.durationMinutes} min, ${w.setsCompleted} sets',
                  ),
              ],
            ),
          ],
          const SectionTitle('Library'),
          RowCard(
            children: [
              InfoRow(
                title: 'Exercise library',
                subtitle: '${exerciseLibrary.length} exercises with form cues',
                onTap: () => open<void>(context, const ExerciseLibraryScreen()),
              ),
              InfoRow(
                title: '12-week programme',
                subtitle: 'Phases and milestones',
                onTap: () => open<void>(
                  context,
                  Scaffold(
                    appBar: AppBar(title: const Text('Programme')),
                    body: const PageBody(children: [ProgrammeView()]),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Protein on training and rest days over four weeks, finished days only.
class _ProteinComparison extends StatelessWidget {
  final List<CompletedWorkout> workouts;
  const _ProteinComparison(this.workouts);

  @override
  Widget build(BuildContext context) => DataView(
    load: (r) async {
      final today = dateOnly(DateTime.now());
      return (await r.logs.summaries(addDays(today, -28), today), await r.profile.targetFor(today));
    },
    builder: (context, d) {
      final trained = {for (final w in workouts) dayKey(w.completedAt)};
      final done = d.$1.where((s) => s.state == DayState.complete);
      final on = [for (final s in done) if (trained.contains(dayKey(s.day))) s.total.protein];
      final off = [for (final s in done) if (!trained.contains(dayKey(s.day))) s.total.protein];
      double avg(List<double> v) => v.fold(0.0, (a, b) => a + b) / v.length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const SectionTitle('Protein and training', note: 'last 4 weeks'),
          if (on.isEmpty || off.isEmpty)
            EmptyCard(
              title: 'Not enough finished days yet',
              message: 'Finish at least one training day and one rest day in the diary to compare them.',
              action: 'Open nutrition diary',
              onAction: () => MainNav.go(context, AppTab.nutrition),
            )
          else
            AppCard(
              children: [
                for (final (l, v) in [('Training days', on), ('Rest days', off)]) ...[
                  Row(
                    children: [
                      Expanded(child: Text(l, style: const TextStyle(fontWeight: FontWeight.w600))),
                      Amount(avg(v), unit: 'g'),
                    ],
                  ),
                  InstrumentBar(avg(v) / d.$2.protein, height: 12),
                  Note('Average of ${v.length} finished ${v.length == 1 ? 'day' : 'days'}'),
                ],
                Note('Bars show the share of your ${whole(d.$2.protein)} g target.'),
              ],
            ),
        ],
      );
    },
  );
}
