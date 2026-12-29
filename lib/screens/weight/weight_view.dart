import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/format.dart';
import '../../data/repositories/repos.dart';
import '../../models/profile.dart';
import '../../theme/app_theme.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';
import '../../widgets/data_view.dart';
import 'weight_entry_screen.dart';

class WeightView extends StatefulWidget {
  const WeightView({super.key});

  @override
  State<WeightView> createState() => _WeightViewState();
}

class _WeightViewState extends State<WeightView> {
  int _days = 91;

  @override
  Widget build(BuildContext context) => DataView(
    load: (r) async => (await r.profile.weights(), await r.profile.load()),
    builder: (context, d) {
      final (all, profile) = d;
      if (all.isEmpty) {
        return EmptyCard(
          title: 'No measurements yet',
          message: 'Add your weight about once a week, at the same time of day.',
          action: 'Add measurement',
          onAction: () => open<void>(context, const WeightEntryScreen()),
        );
      }
      final unit = all.first.unit;
      double v(WeightLog w) => unit == 'lb' ? w.kg * WeightLog.lbPerKg : w.kg;
      final latest = all.first;
      final change = all.length > 1 ? v(latest) - v(all[1]) : null;
      final from = addDays(DateTime.now(), -_days);
      final shown = all.where((w) => !w.day.isBefore(from)).toList().reversed.toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Panel(
            children: [
              Reading(
                label: 'Latest, ${longDate(latest.day)}',
                value: v(latest).toStringAsFixed(1),
                unit: unit,
                right: change == null
                    ? null
                    : '${change > 0.049 ? '+' : ''}${change.toStringAsFixed(1)} $unit',
                rightMuted: change == null ? null : 'since ${longDate(all[1].day)}',
              ),
              if (shown.length > 1) ...[
                DateLine(
                  points: [for (final w in shown) (w.day, v(w))],
                  semantics:
                      'Weight from ${v(shown.first).toStringAsFixed(1)} on ${longDate(shown.first.day)} '
                      'to ${v(shown.last).toStringAsFixed(1)} $unit on ${longDate(shown.last.day)}',
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 16,
                  children: [
                    for (final w in [shown.first, shown.last])
                      Note(
                        '${shortDate(w.day)}, ${v(w).toStringAsFixed(1)}',
                        color: AppTheme.onPanelMuted,
                      ),
                  ],
                ),
              ] else
                const Note('Add another measurement to see a trend.', color: AppTheme.onPanelMuted),
            ],
          ),
          ChoicePills(
            choices: const [Choice(31, '1 month'), Choice(91, '3 months'), Choice(366, '1 year')],
            selected: _days,
            onChanged: (d) => setState(() => _days = d),
          ),
          if (profile?.goalWeightKg case final goal?) _goal(all, goal, unit),
          FilledButton.icon(
            onPressed: () => open<void>(context, WeightEntryScreen(unit: unit)),
            icon: const Icon(Icons.add),
            label: const Text('Add measurement'),
          ),
          const SectionTitle('Measurements'),
          RowCard(
            children: [
              for (final w in all.take(60))
                InfoRow(
                  title: '${w.shown.toStringAsFixed(1)} ${w.unit}',
                  subtitle: '${longDate(w.day)} ${w.day.year}${w.note == null ? '' : ', ${w.note}'}',
                  onTap: () => open<void>(context, WeightEntryScreen(edit: w)),
                  trailing: IconButton(
                    tooltip: 'Delete measurement from ${longDate(w.day)}',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(w),
                  ),
                ),
            ],
          ),
        ],
      );
    },
  );

  Future<void> _delete(WeightLog w) async {
    final repos = context.read<Repos>();
    if (!await confirm(context, 'Delete this measurement?', '${longDate(w.day)} will be removed.', 'Delete')) {
      return;
    }
    if (!mounted || !await guard(context, () => repos.profile.deleteWeight(w.id!)) || !mounted) return;
    toast(
      context,
      'Measurement deleted',
      action: 'Undo',
      onAction: () => repos.profile.saveWeight(WeightLog(kg: w.kg, unit: w.unit, day: w.day, note: w.note)),
    );
  }

  Widget _goal(List<WeightLog> all, double goal, String unit) {
    final start = all.last.kg, now = all.first.kg;
    final k = unit == 'lb' ? WeightLog.lbPerKg : 1.0;
    final left = (goal - now).abs();
    final reached = left < 0.05 || (goal - start).sign != 0 && (goal - now).sign != (goal - start).sign;
    final share = goal == start ? 1.0 : (now - start) / (goal - start);
    return AppCard(
      children: [
        SectionTitle(
          'Towards ${trim1(goal * k)} $unit',
          note: reached ? 'Reached' : '${trim1(left * k)} $unit to go',
        ),
        InstrumentBar(reached ? 1 : share, height: 12),
        Note('Started at ${trim1(start * k)} $unit on ${longDate(all.last.day)}.'),
      ],
    );
  }
}
