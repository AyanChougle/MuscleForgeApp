import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/format.dart';
import '../../core/ids.dart';
import '../../data/repositories/repos.dart';
import '../../models/food.dart';
import '../../models/food_log.dart';
import '../../services/calorie_range.dart';
import '../../services/nutrition_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../food_database/custom_food_screen.dart';
import '../diary/accuracy_screen.dart';
import '../food_database/recipe_screen.dart';
import 'food_log_screen.dart';

/// Asks how many grams one household unit weighs. Never assumed.
Future<double?> askGrams(BuildContext context, String title, {String? help}) {
  final c = TextEditingController();
  final form = GlobalKey<FormState>();
  return showDialog<double>(
    context: context,
    builder: (d) => AlertDialog(
      title: Text(title),
      content: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            if (help != null) Text(help),
            NumberField(
              controller: c,
              label: 'Weight',
              unit: 'g',
              check: between(1, 3000, 'a weight'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (form.currentState!.validate()) Navigator.pop(d, parseNumber(c.text));
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

/// Portion editor for a new entry, or for an existing one when [edit] is set.
class FoodDetailScreen extends StatefulWidget {
  final Food food;
  final MealType? meal;
  final DateTime? day;
  final FoodLog? edit;
  const FoodDetailScreen({super.key, required this.food, this.meal, this.day, this.edit});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  late Food _food = widget.food;
  late final _quantity = TextEditingController(text: '100');
  late String _unit = _base;
  late MealType _meal =
      widget.edit?.meal ?? widget.meal ?? MealType.forTime(DateTime.now());
  List<ServingUnit> _units = const [];
  late Cooking _cooking = widget.edit?.cooking ?? Cooking.usual;
  final _clientId = newId();
  bool _saving = false, _touched = false;

  String get _base => _food.isLiquid ? 'ml' : 'g';
  static const _household = ['katori', 'bowl', 'cup', 'piece', 'plate', 'glass', 'tablespoon'];

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    if (e != null) {
      _quantity.text = trim1(e.quantity);
      _unit = e.unit;
    }
    _loadUnits(first: true);
  }

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _loadUnits({bool first = false}) async {
    final u = await context.read<Repos>().foods.units(_food.id!);
    if (!mounted) return;
    setState(() {
      _units = u;
      if (first && !_touched && widget.edit == null && u.isNotEmpty) {
        _unit = u.first.label;
        _quantity.text = '1';
      }
    });
  }

  double get _qty => parseNumber(_quantity.text) ?? 0;

  double get _grams {
    if (_unit == 'g' || _unit == 'ml') return _qty;
    for (final u in _units) {
      if (u.label == _unit) return _qty * u.grams;
    }
    final e = widget.edit;
    return e != null && e.unit == _unit && e.grams != null ? _qty * e.grams! / e.quantity : 0;
  }

  PortionSource get _portion {
    if (_unit == 'g' || _unit == 'ml') return PortionSource.weighed;
    return _units.any((u) => u.label == _unit && !u.typical)
        ? PortionSource.ownUnit
        : PortionSource.typicalUnit;
  }

  Nutrients get _values => _food.per100gFor(_cooking).forGrams(_grams);
  CalorieRange get _range =>
      CalorieRange.forFood(_food, _values.calories, _portion, _cooking);

  Future<void> _weigh() async {
    final g = await askGrams(
      context,
      'Your $_unit of ${_food.name}',
      help: 'Weigh one $_unit the way you serve it. It replaces the typical weight for this food.',
    );
    if (g == null || !mounted) return;
    if (await guard(
      context,
      () => context.read<Repos>().foods.saveUnit(_food.id!, ServingUnit(_unit, g)),
    )) {
      await _loadUnits();
    }
  }

  bool get _valid => _qty > 0 && _grams > 0 && _grams <= 5000;

  void _step(int dir) {
    final by = _unit == _base ? 10.0 : 0.5;
    final next = (_qty + dir * by).clamp(by, 5000.0);
    setState(() {
      _touched = true;
      _quantity.text = trim1(next);
    });
  }

  Future<void> _newUnit() async {
    final label = await showModalBottomSheet<String>(
      context: context,
      builder: (c) => SafeArea(
        child: PageBody(
          children: [
            const SectionTitle('Which unit do you use?'),
            ChoicePills<String>(
              choices: [
                for (final h in _household)
                  if (!_units.any((u) => u.label == h)) Choice(h, h),
              ],
              selected: null,
              onChanged: (v) => Navigator.pop(c, v),
            ),
          ],
        ),
      ),
    );
    if (label == null || !mounted) return;
    final g = await askGrams(
      context,
      'One $label of ${_food.name}',
      help: 'Weigh it once. It will be remembered for this food only.',
    );
    if (g == null || !mounted) return;
    if (await guard(
      context,
      () => context.read<Repos>().foods.saveUnit(_food.id!, ServingUnit(label, g)),
    )) {
      await _loadUnits();
      if (mounted) {
        setState(() {
          _touched = true;
          _unit = label;
          _quantity.text = '1';
        });
      }
    }
  }

  Future<void> _save() async {
    if (_saving || !_valid) return;
    setState(() => _saving = true);
    final repos = context.read<Repos>();
    final e = widget.edit;
    final log = FoodLog(
      id: e?.id,
      clientId: e?.clientId ?? _clientId,
      foodId: _food.id,
      name: _food.name,
      quantity: _qty,
      unit: _unit,
      grams: _grams,
      nutrients: _values,
      caloriesLow: _range.low,
      caloriesHigh: _range.high,
      cooking: _cooking,
      meal: _meal,
      day: e?.day ?? widget.day ?? dateOnly(DateTime.now()),
      loggedAt: e?.loggedAt ?? DateTime.now(),
      method: e?.method ?? InputMethod.manual,
      status: _food.quality == FoodQuality.user
          ? EstimationStatus.userEntered
          : EstimationStatus.sourced,
    );
    final ok = await guard(context, () => e == null ? repos.logs.add(log) : repos.logs.update(log));
    if (!mounted) return;
    if (ok) {
      toast(context, e == null ? '${_food.name} added to ${_meal.label.toLowerCase()}' : 'Saved');
      Navigator.pop(context);
    } else {
      setState(() => _saving = false);
    }
  }

  Future<void> _favourite() async {
    final on = !_food.favourite;
    if (await guard(context, () => context.read<Repos>().foods.setFavourite(_food.id!, on))) {
      await _reload();
    }
  }

  Future<void> _reload() async {
    final f = await context.read<Repos>().foods.byId(_food.id!);
    if (f != null && mounted) setState(() => _food = f);
    await _loadUnits();
  }

  Future<void> _editFood() async {
    final repos = context.read<Repos>();
    final rid = _food.recipeId;
    if (rid != null) {
      final r = await repos.foods.recipe(rid);
      if (r != null && mounted) await open<void>(context, RecipeScreen(recipe: r));
    } else {
      await open<void>(context, CustomFoodScreen(food: _food));
    }
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final n = _values;
    final r = _range;
    final p = _food.per100g;
    return Scaffold(
      appBar: AppBar(
        title: Text(_food.name),
        actions: [
          IconButton(
            tooltip: _food.favourite ? 'Remove from favourites' : 'Save as favourite',
            onPressed: _favourite,
            icon: Icon(_food.favourite ? Icons.star : Icons.star_border),
          ),
        ],
      ),
      body: PageBody(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Note(_food.category),
              StatusTag(
                _food.recipeId != null ? 'Your recipe' : _food.quality.label,
                dashed: _food.quality == FoodQuality.typical,
              ),
            ],
          ),
          Panel(
            children: [
              Reading(
                label: 'This portion',
                value: whole(n.calories),
                unit: 'kcal',
                rightMuted: '${whole(p.calories)} kcal per 100 $_base',
              ),
              if (_grams > 0)
                Note(
                  'Likely ${whole(r.low)} to ${whole(r.high)} kcal. '
                  '${_portion == PortionSource.weighed ? 'The amount is weighed, so the rest is the recipe.' : 'Weighing it narrows this.'}',
                  color: AppTheme.onPanelMuted,
                ),
            ],
          ),
          MacroRow(n),
          const SectionTitle('Portion'),
          AppCard(
            children: [
              Row(
                spacing: 12,
                children: [
                  IconButton.outlined(
                    tooltip: 'Decrease',
                    style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
                    onPressed: () => _step(-1),
                    icon: const Icon(Icons.remove),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _quantity,
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: barlow(fontSize: 34, fontWeight: FontWeight.w700),
                      decoration: InputDecoration(
                        labelText: 'Quantity',
                        suffixText: _unit,
                        errorText: _valid
                            ? null
                            : _qty > 0
                            ? 'Enter 5 kg or less.'
                            : 'Enter an amount above 0.',
                      ),
                      onChanged: (_) => setState(() => _touched = true),
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Increase',
                    style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
                    onPressed: () => _step(1),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              if (_unit != 'g' && _unit != 'ml' && _grams > 0)
                Note('${trim1(_qty)} $_unit is ${whole(_grams)} g'),
              if (_base == 'ml') const Note('1 ml is counted as 1 g.'),
            ],
          ),
          ChoicePills<String>(
            choices: [
              Choice(_base, _base == 'g' ? 'Grams' : 'Millilitres'),
              for (final u in _units) Choice(u.label, '${u.label} (${trim1(u.grams)} g)'),
              const Choice('+', 'Add a unit'),
            ],
            selected: _unit,
            onChanged: (v) {
              if (v == '+') {
                _newUnit();
                return;
              }
              setState(() {
                _touched = true;
                if ((v == _base) != (_unit == _base)) _quantity.text = v == _base ? '100' : '1';
                _unit = v;
              });
            },
          ),
          if (_portion == PortionSource.typicalUnit)
            OutlinedButton(onPressed: _weigh, child: Text('Set the weight of my $_unit')),
          if (_food.oilStep > 0) ...[
            const SectionTitle('Oil and ghee'),
            ChoicePills(
              choices: [for (final c in Cooking.values) Choice(c, c.label)],
              selected: _cooking,
              onChanged: (c) => setState(() => _cooking = c),
            ),
          ],
          const SectionTitle('Meal'),
          MealPills(selected: _meal, onChanged: (m) => setState(() => _meal = m)),
          SectionTitle('Per 100 $_base'),
          RowCard(
            children: [
              InfoRow(title: 'Protein', trailing: Text('${trim1(p.protein)} g')),
              InfoRow(title: 'Carbohydrates', trailing: Text('${trim1(p.carbs)} g')),
              InfoRow(title: 'Fat', trailing: Text('${trim1(p.fat)} g')),
              InfoRow(
                title: 'Source',
                subtitle: switch (_food.source) {
                  'user' => 'Entered by you',
                  'recipe' => 'Calculated from your recipe',
                  _ => '${_food.source}, ${_food.sourceVersion}. Approximate values.',
                },
              ),
            ],
          ),
          OutlinedButton(
            onPressed: () => open<void>(context, const AccuracyScreen()),
            child: const Text('How accurate is this?'),
          ),
          if (_food.quality == FoodQuality.typical)
            const Note(
              'Typical values are averages. For packaged food use the label, and for home cooking build your own recipe.',
            ),
          if (_food.quality == FoodQuality.user)
            OutlinedButton(
              onPressed: _editFood,
              child: Text(_food.recipeId != null ? 'Edit recipe' : 'Edit food values'),
            ),
        ],
      ),
      bottomNavigationBar: BottomAction(
        child: FilledButton(
          onPressed: _valid && !_saving ? _save : null,
          child: Text(widget.edit != null ? 'Save changes' : 'Add to ${_meal.label.toLowerCase()}'),
        ),
      ),
    );
  }
}

class MacroRow extends StatelessWidget {
  final Nutrients n;
  const MacroRow(this.n, {super.key});

  @override
  Widget build(BuildContext context) => AppCard(
    children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 20,
        runSpacing: 8,
        children: [
          for (final (l, v) in [('Protein', n.protein), ('Carbs', n.carbs), ('Fat', n.fat)])
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${trim1(v)} g',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                Note(l),
              ],
            ),
        ],
      ),
    ],
  );
}
