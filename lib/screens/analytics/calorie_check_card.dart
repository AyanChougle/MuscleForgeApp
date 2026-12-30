import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/format.dart';
import '../../data/repositories/repos.dart';
import '../../models/profile.dart';
import '../../services/calorie_check.dart';
import '../../services/nutrition_service.dart';
import '../../widgets/common.dart';
import '../../widgets/data_view.dart';
import '../diary/accuracy_screen.dart';

class CalorieCheckCard extends StatelessWidget {
  const CalorieCheckCard({super.key});

  Future<void> _apply(BuildContext context, Nutrients now, Nutrients next) async {
    final repos = context.read<Repos>();
    final ok = await confirm(
      context,
      'Change your calorie target?',
      '${whole(now.calories)} to ${whole(next.calories)} kcal from today. Protein stays at ${whole(next.protein)} g; '
          'carbohydrates change to ${whole(next.carbs)} g. Check again in two weeks.',
      'Change target',
    );
    if (ok && context.mounted) {
      await guard(context, () => repos.profile.saveTarget(next, accepted: true));
    }
  }

  @override
  Widget build(BuildContext context) => DataView(
    load: (r) async {
      final end = addDays(dateOnly(DateTime.now()), -1);
      final days = await r.logs.summaries(addDays(end, 1 - CalorieCheck.window), end);
      final p = (await r.profile.load())!;
      final t = await r.profile.targetFor(DateTime.now());
      final c = CalorieCheck.of(
        days: days,
        weights: await r.profile.weights(),
        goal: p.goal,
        target: t.calories,
      );
      return (c, p, t);
    },
    builder: (context, d) {
      final (c, p, target) = d;
      final young = p.birthYear != null && DateTime.now().year - p.birthYear! <= 18;
      final per = '${c.kgPerWeek >= 0 ? '+' : ''}${c.kgPerWeek.toStringAsFixed(2)} kg a week';
      final next = CalorieCheck.adjust(target, c.change);
      return AppCard(
        children: [
          const SectionTitle('Calorie check', note: 'last 4 weeks'),
          if (c.verdict == CheckVerdict.needMoreData)
            Text(
              'This compares your log with your weight, so it can correct for oil and portions the log missed. '
              'So far: ${c.completeDays} of ${CalorieCheck.minDays} finished days and '
              '${c.weighIns} of ${CalorieCheck.minWeighIns} weigh-ins, spread over at least two weeks.',
            )
          else ...[
            Text(
              'You logged about ${whole(c.averageIntake)} kcal a day and your weight changed by $per. '
              'By your own logging, about ${whole(c.balance)} kcal would keep it steady.',
            ),
            Text(
              switch (c.verdict) {
                CheckVerdict.onTrack when p.goal == Goal.custom =>
                  'Your goal is custom, so no target change is suggested.',
                CheckVerdict.onTrack =>
                  'This fits your ${p.goal.label.toLowerCase()} goal. Keep the current target.',
                CheckVerdict.tooSlow => 'This is slower than your ${p.goal.label.toLowerCase()} goal needs.',
                _ => 'This is faster than your ${p.goal.label.toLowerCase()} goal needs.',
              },
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (c.change != 0 && !young)
              FilledButton(
                onPressed: () => _apply(context, target, next),
                child: Text('Review ${whole(next.calories)} kcal'),
              ),
            const Note('Water, salt and meal timing move weight too. This is an estimate, not medical advice.'),
          ],
          TextButton(
            onPressed: () => open<void>(context, const AccuracyScreen()),
            child: const Text('How accurate are the calories?'),
          ),
        ],
      );
    },
  );
}
