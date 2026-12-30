import 'package:flutter/material.dart';

import '../../core/dates.dart';
import '../../core/format.dart';
import '../../models/food_log.dart';
import '../../services/analytics_service.dart';
import '../../services/nutrition_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';
import '../../widgets/data_view.dart';
import '../diary/diary_screen.dart';
import 'calorie_check_card.dart';

class NutritionView extends StatefulWidget {
  const NutritionView({super.key});

  @override
  State<NutritionView> createState() => _NutritionViewState();
}

class _NutritionViewState extends State<NutritionView> {
  int _days = 7; // 0 means a custom range
  DateTimeRange? _custom;
  bool _protein = false;

  DateTimeRange get _range {
    final c = _custom;
    if (_days == 0 && c != null) return c;
    final today = dateOnly(DateTime.now());
    return DateTimeRange(start: addDays(today, 1 - _days), end: today);
  }

  Future<void> _pick(int v) async {
    if (v != 0) {
      setState(() => _days = v);
      return;
    }
    final today = dateOnly(DateTime.now());
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: today,
      initialDateRange: _range,
    );
    if (r == null || !mounted) return;
    if (r.duration.inDays > 366) {
      toast(context, 'Choose a year or less.');
      return;
    }
    setState(() {
      _custom = r;
      _days = 0;
    });
  }

  void _open(DateTime d) => open<void>(context, DiaryScreen(day: d));

  @override
  Widget build(BuildContext context) {
    final r = _range;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        ChoicePills(
          choices: [
            const Choice(7, '7 days'),
            const Choice(30, '30 days'),
            Choice(0, _days == 0 ? '${shortDate(r.start)} to ${shortDate(r.end)}' : 'Custom'),
          ],
          selected: _days,
          onChanged: _pick,
        ),
        DataView(
          deps: (r.start, r.end),
          load: (repos) async {
            final days = await repos.logs.summaries(r.start, r.end);
            return (days, await repos.profile.targetsFor(days.map((d) => d.day)));
          },
          builder: (context, d) => _content(context, d.$1, d.$2),
        ),
        const CalorieCheckCard(),
      ],
    );
  }

  Widget _content(BuildContext context, List<DaySummary> days, Map<DateTime, Nutrients> targets) {
    final s = analyse(days, targets);
    final avg = s.average;
    final target = targets[days.last.day]!;
    final partial = days.where((d) => d.state == DayState.partial).length;
    final none = days.where((d) => d.state == DayState.none).length;
    final (p, c, f) = s.macroShares;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (avg == null)
          const EmptyCard(
            title: 'No complete days yet',
            message:
                'Log a day, then tap Finish day in the diary. Averages use finished days only, so a missed meal never looks like a low day.',
          )
        else
          _Pair('${whole(avg.calories)} kcal', 'average per day', '${whole(avg.protein)} g', 'average protein'),
        Panel(
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _protein ? 'Protein by day' : 'Calories by day',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: AppTheme.lime),
                  onPressed: () => setState(() => _protein = !_protein),
                  child: Text(_protein ? 'Show calories' : 'Show protein'),
                ),
              ],
            ),
            DayBars(
              days: days,
              value: (d) => _protein ? d.total.protein : d.total.calories,
              target: _protein ? target.protein : target.calories,
              unit: _protein ? 'grams' : 'kilocalories',
              onOpen: _open,
            ),
            Note(
              'Line: target ${_protein ? '${whole(target.protein)} g' : '${whole(target.calories)} kcal'}. '
              '${s.completeDays} complete, $partial partly logged, $none not logged. Tap a day to open it.',
              color: AppTheme.onPanelMuted,
            ),
          ],
        ),
        if (avg != null) ...[
          AppCard(
            children: [
              const SectionTitle('Where calories came from'),
              ExcludeSemantics(
                child: SizedBox(
                  height: 28,
                  child: Row(
                    spacing: 3,
                    children: [
                      for (final (v, bg, fg) in [
                        (p, AppTheme.textPrimary, Colors.white),
                        (c, AppTheme.lime, AppTheme.textPrimary),
                        (f, AppTheme.onPanelMuted, AppTheme.textPrimary),
                      ])
                        if (v > 0)
                          Expanded(
                            flex: (v * 1000).round().clamp(1, 1000),
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
                              child: Center(
                                child: FittedBox(
                                  child: Text(
                                    '${(v * 100).round()}%',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg),
                                  ),
                                ),
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
              Text(
                'Protein ${(p * 100).round()}%, ${whole(avg.protein)} g. '
                'Carbs ${(c * 100).round()}%, ${whole(avg.carbs)} g. '
                'Fat ${(f * 100).round()}%, ${whole(avg.fat)} g.',
              ),
            ],
          ),
          const SectionTitle('Goals reached'),
          RowCard(
            children: [
              InfoRow(
                title: 'Calories within 5% of target',
                trailing: Text('${s.calorieGoalDays} of ${s.completeDays} days'),
              ),
              InfoRow(
                title: 'Protein target met',
                trailing: Text('${s.proteinGoalDays} of ${s.completeDays} days'),
              ),
            ],
          ),
          if (s.completeDays > 1)
            _Pair(
              whole(s.highest!.total.calories),
              'highest, ${shortWeekday(s.highest!.day)} ${shortDate(s.highest!.day)}',
              whole(s.lowest!.total.calories),
              'lowest complete, ${shortWeekday(s.lowest!.day)} ${shortDate(s.lowest!.day)}',
            ),
        ],
      ],
    );
  }
}

class _Pair extends StatelessWidget {
  final String a, al, b, bl;
  const _Pair(this.a, this.al, this.b, this.bl);

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final (v, l) in [(a, al), (b, bl)])
          Expanded(
            child: AppCard(
              spacing: 2,
              children: [
                Text(v, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                Note(l),
              ],
            ),
          ),
      ],
    ),
  );
}
