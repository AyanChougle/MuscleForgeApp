import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/format.dart';
import '../../data/repositories/repos.dart';
import '../../models/food.dart';
import '../../models/food_log.dart';
import '../../services/analytics_service.dart';
import '../../services/day_service.dart';
import '../../services/nutrition_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/data_view.dart';
import '../food_logging/food_detail_screen.dart';
import '../food_logging/food_log_screen.dart';
import '../nutrition_screen.dart';
import 'accuracy_screen.dart';

enum _Range { day, week, month }

class DiaryScreen extends StatefulWidget {
  /// Opens on this day; the Nutrition tab uses today.
  final DateTime? day;
  const DiaryScreen({super.key, this.day});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  _Range _range = _Range.day;
  late DateTime _day = widget.day ?? dateOnly(DateTime.now());

  DateTime get _today => dateOnly(DateTime.now());

  void _move(int by) => setState(
    () => _day = switch (_range) {
      _Range.day => addDays(_day, by),
      _Range.week => addDays(_day, 7 * by),
      _Range.month => DateTime(_day.year, _day.month + by),
    },
  );

  bool get _atEnd => switch (_range) {
    _Range.day => !_day.isBefore(_today),
    _Range.week => !startOfWeek(_day).isBefore(startOfWeek(_today)),
    _Range.month => _day.year * 12 + _day.month >= _today.year * 12 + _today.month,
  };

  String get _label {
    if (_range == _Range.month) return '${monthName(_day.month)} ${_day.year}';
    if (_range == _Range.week) {
      final s = startOfWeek(_day);
      return '${shortDate(s)} to ${shortDate(addDays(s, 6))}';
    }
    if (_day == _today) return 'Today, ${longDate(_day)}';
    return '${weekdayName(_day)}, ${longDate(_day)}';
  }

  void _openDay(DateTime d) => setState(() {
    _day = d;
    _range = _Range.day;
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_range == _Range.day ? 'Meal diary' : 'Meal history')),
    body: PageBody(
      children: [
        Segments(
          choices: const [
            Choice(_Range.day, 'Day'),
            Choice(_Range.week, 'Week'),
            Choice(_Range.month, 'Month'),
          ],
          selected: _range,
          onChanged: (r) => setState(() => _range = r),
        ),
        Row(
          children: [
            IconButton(
              tooltip: 'Previous ${_range.name}',
              onPressed: () => _move(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: TextButton(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _day.isAfter(_today) ? _today : _day,
                    firstDate: DateTime(2020),
                    lastDate: _today,
                  );
                  if (d != null) setState(() => _day = d);
                },
                child: Text(_label, textAlign: TextAlign.center),
              ),
            ),
            IconButton(
              tooltip: 'Next ${_range.name}',
              onPressed: _atEnd ? null : () => _move(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        switch (_range) {
          _Range.day => DataView(
            key: const ValueKey('day'),
            deps: _day,
            load: (r) => DayData.load(r, _day),
            builder: (context, d) => _Day(d),
          ),
          _Range.week => DataView(
            key: const ValueKey('week'),
            deps: startOfWeek(_day),
            load: (r) => r.logs.summaries(startOfWeek(_day), addDays(startOfWeek(_day), 6)),
            builder: (context, d) => _Week(d, _openDay),
          ),
          _Range.month => DataView(
            key: const ValueKey('month'),
            deps: (_day.year, _day.month),
            load: (r) => r.logs.summaries(
              DateTime(_day.year, _day.month),
              DateTime(_day.year, _day.month + 1, 0),
            ),
            builder: (context, d) => _Month(d, _openDay),
          ),
        },
        if (_range == _Range.day) ...[
          const SectionTitle('Plans and learning'),
          RowCard(
            children: [
              InfoRow(
                title: 'How accurate are the calories?',
                subtitle: 'What the ranges mean and how to narrow them',
                onTap: () => open<void>(context, const AccuracyScreen()),
              ),
              for (final (i, t, s) in const [
                (0, 'Weekly meal plan', '7 days of high-protein meals'),
                (1, 'Meal library', '7 meals with ingredients and steps'),
                (2, 'Nutrition science', '5 short reads'),
              ])
                InfoRow(
                  title: t,
                  subtitle: s,
                  onTap: () => open<void>(context, NutritionScreen(initialTab: i)),
                ),
            ],
          ),
        ],
      ],
    ),
  );
}

class _Day extends StatelessWidget {
  final DayData d;
  const _Day(this.d);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      Panel(
        children: [
          Reading(
            label: 'Eaten',
            value: whole(d.total.calories),
            unit: 'kcal',
            right: d.over > 0 ? '${whole(d.over)} over' : '${whole(d.remaining)} left',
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
        ],
      ),
      MacroRow(d.total),
      for (final m in MealType.values) _Meal(d, m),
      if (d.logs.isNotEmpty)
        AppCard(
          children: [
            Text(
              d.complete
                  ? 'This day is complete and counts in your averages.'
                  : 'Finish the day when everything is logged, so it counts in your averages.',
            ),
            OutlinedButton(
              onPressed: () => guard(
                context,
                () => context.read<Repos>().logs.setComplete(d.day, !d.complete),
              ),
              child: Text(d.complete ? 'Reopen day' : 'Finish day'),
            ),
          ],
        ),
    ],
  );
}

enum _LogAction { edit, move, delete }

class _Meal extends StatelessWidget {
  final DayData d;
  final MealType meal;
  const _Meal(this.d, this.meal);

  Future<void> _edit(BuildContext context, FoodLog l) async {
    final repos = context.read<Repos>();
    final food = l.foodId == null ? null : await repos.foods.byId(l.foodId!);
    if (!context.mounted) return;
    // Scale from the stored values, so an edit never pulls in newer food data.
    final g = l.grams;
    if (g == null) {
      toast(context, 'This entry has no weight. Delete it and add it again.');
      return;
    }
    final snapshot = Food(
      id: food?.id,
      name: l.name,
      category: food?.category ?? 'Regional dishes',
      per100g: Food.withoutCooking(l.nutrients * (100 / g), food?.oilStep ?? 0, l.cooking),
      spread: food?.spread ?? 0.15,
      oilStep: food?.oilStep ?? 0,
      aka: food?.aka ?? '',
      source: food?.source ?? 'user',
      sourceVersion: food?.sourceVersion ?? '1',
      quality: food?.quality ?? FoodQuality.user,
      favourite: food?.favourite ?? false,
      recipeId: food?.recipeId,
    );
    if (snapshot.id != null) {
      await open<void>(context, FoodDetailScreen(food: snapshot, edit: l));
      return;
    }
    final grams = await askGrams(context, 'How much ${l.name}?');
    if (grams == null || !context.mounted) return;
    await guard(
      context,
      () => repos.logs.update(
        FoodLog(
          id: l.id,
          clientId: l.clientId,
          name: l.name,
          quantity: grams,
          unit: 'g',
          grams: grams,
          nutrients: l.nutrients * (grams / g),
          caloriesLow: l.caloriesLow == null ? null : l.caloriesLow! * grams / g,
          caloriesHigh: l.caloriesHigh == null ? null : l.caloriesHigh! * grams / g,
          cooking: l.cooking,
          meal: l.meal,
          day: l.day,
          loggedAt: l.loggedAt,
          method: l.method,
          status: l.status,
          confidence: l.confidence,
        ),
      ),
    );
  }

  Future<void> _act(BuildContext context, FoodLog l, _LogAction a) async {
    final repos = context.read<Repos>();
    switch (a) {
      case _LogAction.edit:
        await _edit(context, l);
      case _LogAction.move:
        final to = await _pickMeal(context, 'Move ${l.name} to');
        if (to != null && context.mounted) await guard(context, () => repos.logs.move(l.id!, to));
      case _LogAction.delete:
        if (!await confirm(context, 'Delete ${l.name}?', 'It will be removed from this day.', 'Delete')) {
          return;
        }
        if (!context.mounted || !await guard(context, () => repos.logs.delete(l.id!))) return;
        if (context.mounted) {
          toast(context, '${l.name} deleted', action: 'Undo', onAction: () => repos.logs.add(l));
        }
    }
  }

  Future<void> _copy(BuildContext context) async {
    final repos = context.read<Repos>();
    final today = dateOnly(DateTime.now());
    final to = await showDatePicker(
      context: context,
      helpText: 'Copy ${meal.label.toLowerCase()} to',
      initialDate: today,
      firstDate: addDays(today, -365),
      lastDate: today,
    );
    if (to == null || !context.mounted) return;
    var n = 0;
    if (await guard(context, () async => n = await repos.logs.copyMeal(d.day, meal, to, meal)) &&
        context.mounted) {
      toast(context, '$n ${n == 1 ? 'food' : 'foods'} copied to ${longDate(to)}');
    }
  }

  Future<void> _repeatYesterday(BuildContext context) async {
    final repos = context.read<Repos>();
    var n = 0;
    if (await guard(
          context,
          () async => n = await repos.logs.copyMeal(addDays(d.day, -1), meal, d.day, meal),
        ) &&
        context.mounted) {
      toast(context, n == 0 ? 'Nothing was logged for that meal the day before.' : 'Copied from the day before');
    }
  }

  @override
  Widget build(BuildContext context) {
    final logs = d.of(meal);
    void add() => open<void>(context, FoodLogScreen(meal: meal, day: d.day));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        SectionTitle(
          meal.label,
          note: logs.isEmpty ? null : '${whole(d.caloriesOf(meal))} kcal',
          action: logs.isEmpty
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Copy ${meal.label.toLowerCase()} to another day',
                      onPressed: () => _copy(context),
                      icon: const Icon(Icons.copy_outlined, size: 20),
                    ),
                    IconButton(
                      tooltip: 'Add to ${meal.label.toLowerCase()}',
                      onPressed: add,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
        ),
        RowCard(
          children: [
            if (logs.isEmpty) ...[
              InfoRow(
                title: 'Add ${meal.label.toLowerCase()}',
                subtitle: 'Nothing logged',
                leading: const Icon(Icons.add),
                onTap: add,
              ),
              InfoRow(
                title: 'Same as the day before',
                leading: const Icon(Icons.replay),
                onTap: () => _repeatYesterday(context),
              ),
            ],
            for (final l in logs)
              InfoRow(
                title: l.name,
                subtitle:
                    '${l.portion}, ${whole(l.nutrients.protein)} g protein${l.isEstimate ? ', photo estimate' : ''}',
                onTap: () => _edit(context, l),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Amount(l.nutrients.calories, approximate: l.isEstimate),
                    PopupMenuButton<_LogAction>(
                      tooltip: 'Edit, move or delete ${l.name}',
                      onSelected: (a) => _act(context, l, a),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: _LogAction.edit, child: Text('Edit portion')),
                        PopupMenuItem(value: _LogAction.move, child: Text('Move to another meal')),
                        PopupMenuItem(value: _LogAction.delete, child: Text('Delete')),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

Future<MealType?> _pickMeal(BuildContext context, String title) => showModalBottomSheet<MealType>(
  context: context,
  builder: (c) => SafeArea(
    child: PageBody(
      children: [
        SectionTitle(title),
        ChoicePills<MealType>(
          choices: [for (final m in MealType.values) Choice(m, m.label)],
          selected: null,
          onChanged: (m) => Navigator.pop(c, m),
        ),
      ],
    ),
  ),
);

class _Week extends StatelessWidget {
  final List<DaySummary> days;
  final ValueChanged<DateTime> onOpen;
  const _Week(this.days, this.onOpen);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final stats = analyse(days, {for (final d in days) d.day: Nutrients.zero});
    final top = days.fold(3000.0, (a, d) => d.total.calories > a ? d.total.calories : a);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Panel(
          children: [
            Reading(
              label: 'Daily average',
              value: stats.average == null ? 'None yet' : whole(stats.average!.calories),
              unit: stats.average == null ? '' : 'kcal',
              right: stats.average == null ? null : '${whole(stats.average!.protein)} g protein',
              rightMuted: '${stats.completeDays} complete ${stats.completeDays == 1 ? 'day' : 'days'}',
            ),
          ],
        ),
        RowCard(
          children: [
            for (final d in days.where((d) => !d.day.isAfter(now)))
              InkWell(
                onTap: () => onOpen(d.day),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 6,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${shortWeekday(d.day)} ${d.day.day}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          if (d.state != DayState.none) Amount(d.total.calories),
                        ],
                      ),
                      if (d.state == DayState.complete)
                        InstrumentBar(d.total.calories / top, height: 12)
                      else if (d.state == DayState.partial)
                        FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: (d.total.calories / top).clamp(0.05, 1),
                          child: const DashedBox(radius: 6, child: SizedBox(height: 12)),
                        ),
                      Note(switch (d.state) {
                        DayState.none => 'Not logged. This is not counted as zero.',
                        DayState.partial => 'Partly logged, ${whole(d.total.protein)} g protein',
                        DayState.complete => '${whole(d.total.protein)} g protein',
                      }),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const Note('Only days you finish count in the average.'),
      ],
    );
  }
}

class _Month extends StatelessWidget {
  final List<DaySummary> days;
  final ValueChanged<DateTime> onOpen;
  const _Month(this.days, this.onOpen);

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final past = days.where((d) => d.day.isBefore(today)).toList();
    int count(DayState s) => past.where((d) => d.state == s).length;
    Widget cell(DaySummary d) {
      final future = d.day.isAfter(today), isToday = d.day == today;
      final words = isToday
          ? 'today'
          : switch (d.state) {
              DayState.complete => 'complete',
              DayState.partial => 'partly logged',
              DayState.none => 'not logged',
            };
      final box = Container(
        constraints: const BoxConstraints(minHeight: 48),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: future
              ? null
              : d.state == DayState.complete
              ? AppTheme.lime
              : d.state == DayState.none && !isToday
              ? AppTheme.divider
              : AppTheme.card,
          border: isToday ? Border.all(width: 2) : null,
        ),
        child: Text(
          '${d.day.day}',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: future ? AppTheme.textSecondary : AppTheme.textPrimary,
          ),
        ),
      );
      return Semantics(
        button: !future,
        label: '${longDate(d.day)}${future ? '' : ', $words'}',
        excludeSemantics: true,
        child: InkWell(
          onTap: future ? null : () => onOpen(d.day),
          child: d.state == DayState.partial && !isToday && !future ? DashedBox(radius: 10, child: box) : box,
        ),
      );
    }

    final cells = <Widget>[
      for (var i = 1; i < days.first.day.weekday; i++) const SizedBox(),
      for (final d in days) cell(d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox());
    }
    Widget key(Widget mark, String text) => Row(
      spacing: 10,
      children: [
        SizedBox(width: 20, height: 20, child: mark),
        Expanded(child: Text(text)),
      ],
    );
    Widget fill(Color c) =>
        DecoratedBox(decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(5)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        AppCard(
          padding: const EdgeInsets.all(10),
          spacing: 4,
          children: [
            ExcludeSemantics(
              child: Row(
                children: [
                  for (final d in const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'])
                    Expanded(
                      child: Text(
                        d,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ),
                ],
              ),
            ),
            for (var i = 0; i < cells.length; i += 7)
              Row(spacing: 4, children: [for (final c in cells.sublist(i, i + 7)) Expanded(child: c)]),
          ],
        ),
        AppCard(
          children: [
            key(fill(AppTheme.lime), '${count(DayState.complete)} complete'),
            key(
              const DashedBox(radius: 5, child: SizedBox.expand()),
              '${count(DayState.partial)} partly logged',
            ),
            key(fill(AppTheme.divider), '${count(DayState.none)} not logged'),
          ],
        ),
        const Note('Tap a day to open its diary. Finished days are marked complete.'),
      ],
    );
  }
}
