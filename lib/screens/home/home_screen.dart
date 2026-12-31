import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../core/dates.dart';
import '../../core/format.dart';
import '../../models/app_state.dart';
import '../../models/food_log.dart';
import '../../models/workout.dart';
import '../../services/day_service.dart';
import '../../services/recognition_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/data_view.dart';
import '../food_logging/food_log_screen.dart';
import '../food_logging/photo_screen.dart';
import '../food_logging/voice_screen.dart';
import '../profile/profile_screen.dart';
import '../training/workout_session_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final now = DateTime.now();
    return Scaffold(
      body: SafeArea(
        child: PageBody(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MuscleForge',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      Note('${weekdayName(now)} ${longDate(now)}'),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Open profile',
                  onPressed: () => open<void>(context, const ProfileScreen()),
                  icon: CircleAvatar(
                    radius: 24,
                    backgroundColor: AppTheme.textPrimary,
                    foregroundColor: Colors.white,
                    child: Text(app.profile?.initials ?? '?'),
                  ),
                ),
              ],
            ),
            DataView(
              load: (r) => DayData.load(r, dateOnly(DateTime.now())),
              builder: (context, d) => _Today(d, app),
            ),
          ],
        ),
      ),
    );
  }
}

class _Today extends StatelessWidget {
  final DayData d;
  final AppState app;
  const _Today(this.d, this.app);

  String get _status {
    final logged = MealType.values.where((m) => d.of(m).isNotEmpty).length;
    if (logged == 0) return 'Log your first meal to start the day.';
    if (d.of(MealType.dinner).isEmpty) {
      return '$logged ${logged == 1 ? 'meal' : 'meals'} logged. Dinner is still open.';
    }
    return '$logged ${logged == 1 ? 'meal' : 'meals'} logged today.';
  }

  @override
  Widget build(BuildContext context) {
    final t = d.total;
    final session = app.nextSession;
    final proteinLeft = d.target.protein - t.protein;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Semantics(
              header: true,
              child: Text("Today's performance", style: Theme.of(context).textTheme.displaySmall),
            ),
            Text(_status, style: const TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
        Panel(
          onTap: () => MainNav.go(context, AppTab.progress),
          children: [
            Reading(
              label: d.over > 0 ? 'Over target by' : 'Calories left',
              value: whole(d.over > 0 ? d.over : d.remaining),
              size: 60,
              right: '${whole(t.calories)} eaten',
              rightMuted: 'of ${whole(d.calorieTarget)}',
            ),
            DayGauge(
              meals: [for (final m in MealType.values) (m.label, d.caloriesOf(m))],
              target: d.calorieTarget,
            ),
            if (d.hasRange)
              Note(
                'Eaten could be ${whole(d.low)} to ${whole(d.high)} kcal, depending on oil and portions.',
                color: AppTheme.onPanelMuted,
              ),
            if (d.exerciseCalories > 0)
              Note(
                'Includes about ${whole(d.exerciseCalories)} kcal for training.',
                color: AppTheme.onPanelMuted,
              ),
            if (d.over > 0)
              const Note('The white section is past your target.', color: AppTheme.onPanelMuted),
          ],
        ),
        _Macros(d),
        _Actions(),
        if (session != null) _SessionCard(session, app),
        SectionTitle(
          "Today's meals",
          action: TextButton(
            onPressed: () => MainNav.go(context, AppTab.nutrition),
            child: const Text('Open diary'),
          ),
        ),
        RowCard(
          children: [
            for (final m in MealType.values)
              if (d.of(m) case final logs when logs.isNotEmpty)
                InfoRow(
                  title: m.label,
                  subtitle: '${logs.map((l) => l.name).join(', ')} at ${clock(logs.first.loggedAt)}',
                  trailing: Amount(d.caloriesOf(m)),
                  onTap: () => MainNav.go(context, AppTab.nutrition),
                )
              else
                InfoRow(
                  title: m.label,
                  subtitle: 'Nothing logged yet',
                  trailing: const Text('Add', style: TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () => open<void>(context, FoodLogScreen(meal: m)),
                ),
          ],
        ),
        Panel(
          spacing: 4,
          children: [
            Text(
              proteinLeft > 0 ? '${proteinLeft.ceil()} g of protein to go' : 'Protein target reached',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            Note(_insight(proteinLeft), color: AppTheme.onPanelMuted),
          ],
        ),
      ],
    );
  }

  /// Uses the user's own portions from today when there are any.
  String _insight(double left) {
    if (left <= 0) return 'You have had ${whole(d.total.protein)} g of your ${whole(d.target.protein)} g.';
    final open = MealType.values.where((m) => d.of(m).isEmpty).length;
    final best = [...d.logs]..sort((a, b) => b.nutrients.protein.compareTo(a.nutrients.protein));
    if (best.isNotEmpty && best.first.nutrients.protein >= 10) {
      final b = best.first;
      return 'Another ${b.name} (${b.portion}) would add ${whole(b.nutrients.protein)} g.';
    }
    return open > 1
        ? 'About ${(left / open).ceil()} g in each of your $open remaining meals.'
        : 'Add a protein source to your next meal.';
  }
}

class _Macros extends StatelessWidget {
  final DayData d;
  const _Macros(this.d);

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Protein', d.total.protein, d.target.protein),
      ('Carbs', d.total.carbs, d.target.carbs),
      ('Fat', d.total.fat, d.target.fat),
    ];
    Widget card((String, double, double) m) {
      final (label, have, target) = m;
      final diff = target - have;
      return AppCard(
        spacing: 7,
        padding: const EdgeInsets.all(12),
        onTap: () => MainNav.go(context, AppTab.progress),
        children: [
          Note(label),
          Text.rich(
            TextSpan(
              text: whole(have),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.1),
              children: [
                TextSpan(
                  text: ' / ${whole(target)} g',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          InstrumentBar(target > 0 ? have / target : 0),
          Text(
            diff >= 0 ? '${whole(diff)} g left' : '${whole(-diff)} g over',
            style: const TextStyle(fontSize: 13),
          ),
        ],
      );
    }

    // Large text or a narrow phone: one card per row.
    if (largeText(context) || MediaQuery.sizeOf(context).width < 350) {
      return Column(spacing: 8, children: [for (final m in items) card(m)]);
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [for (final m in items) Expanded(child: card(m))],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      FilledButton.icon(
        onPressed: () => open<void>(context, const FoodLogScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Add food'),
      ),
      Row(
        spacing: 8,
        children: [
          if (context.read<FoodRecognitionService>().isConfigured)
            Expanded(
            child: OutlinedButton.icon(
              onPressed: () => open<void>(context, const PhotoScreen()),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Scan meal'),
            ),
          ),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => open<void>(context, const VoiceScreen()),
              icon: const Icon(Icons.mic_none),
              label: const Text('Voice log'),
            ),
          ),
        ],
      ),
    ],
  );
}

class _SessionCard extends StatelessWidget {
  final WorkoutSession session;
  final AppState app;
  const _SessionCard(this.session, this.app);

  @override
  Widget build(BuildContext context) => AppCard(
    children: [
      Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Note('Week ${app.currentWeek}, ${app.currentPhase}'),
                Text(session.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                Note('${session.exerciseIds.length} exercises, about ${session.estimatedMinutes} min'),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => open<void>(context, WorkoutSessionScreen(session: session)),
            child: const Text('Start'),
          ),
        ],
      ),
    ],
  );
}
