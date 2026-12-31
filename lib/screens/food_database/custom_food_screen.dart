import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../data/repositories/repos.dart';
import '../../models/food.dart';
import '../../services/nutrition_service.dart';
import '../../widgets/common.dart';

class CustomFoodScreen extends StatefulWidget {
  final Food? food;
  final String name;
  const CustomFoodScreen({super.key, this.food, this.name = ''});

  @override
  State<CustomFoodScreen> createState() => _CustomFoodScreenState();
}

class _CustomFoodScreenState extends State<CustomFoodScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.food?.name ?? widget.name);
  late final _kcal = _number(widget.food?.per100g.calories);
  late final _protein = _number(widget.food?.per100g.protein);
  late final _carbs = _number(widget.food?.per100g.carbs);
  late final _fat = _number(widget.food?.per100g.fat);
  late String _category = widget.food?.category ?? foodCategories.first;
  bool _saving = false;

  static TextEditingController _number(double? v) =>
      TextEditingController(text: v == null ? '' : trim1(v));

  @override
  void dispose() {
    for (final c in [_name, _kcal, _protein, _carbs, _fat]) {
      c.dispose();
    }
    super.dispose();
  }

  Nutrients get _values => Nutrients(
    parseNumber(_kcal.text) ?? 0,
    parseNumber(_protein.text) ?? 0,
    parseNumber(_carbs.text) ?? 0,
    parseNumber(_fat.text) ?? 0,
  );

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final v = _values;
    if (v.protein + v.carbs + v.fat > 101) {
      toast(context, 'Protein, carbs and fat cannot add up to more than 100 g.');
      return;
    }
    if ((v.macroCalories - v.calories).abs() > 40 &&
        (v.macroCalories - v.calories).abs() > v.calories * 0.25) {
      final ok = await confirm(
        context,
        'Check the calories',
        'These macros add up to about ${whole(v.macroCalories)} kcal, but you entered ${whole(v.calories)}. '
            'Some labels list kilojoules.',
        'Save anyway',
      );
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    final ok = await guard(
      context,
      () => context.read<Repos>().foods.saveCustom(
        Food(
          id: widget.food?.id,
          name: _name.text.trim(),
          category: _category,
          per100g: v,
          favourite: widget.food?.favourite ?? false,
          aka: widget.food?.aka ?? '',
        ),
      ),
    );
    if (!mounted) return;
    if (ok) {
      toast(context, 'Food saved');
      Navigator.pop(context);
    } else {
      setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final repos = context.read<Repos>();
    if (!await confirm(
      context,
      'Remove this food?',
      'It leaves search. Meals you already logged stay as they are.',
      'Remove',
    )) {
      return;
    }
    await repos.foods.archive(widget.food!.id!);
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final u = _category == 'Drinks' ? 'ml' : 'g';
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.food == null ? 'Custom food' : 'Edit food'),
        actions: [
          if (widget.food != null)
            IconButton(tooltip: 'Remove food', onPressed: _delete, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: Form(
        key: _form,
        child: PageBody(
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 60,
              decoration: const InputDecoration(labelText: 'Food name'),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Enter a name.' : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: _category,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [for (final c in foodCategories) DropdownMenuItem(value: c, child: Text(c))],
              onChanged: (v) => setState(() => _category = v!),
            ),
            SectionTitle('Values per 100 $u'),
            NumberField(controller: _kcal, label: 'Calories', unit: 'kcal', check: between(0, 900, 'calories')),
            NumberField(controller: _protein, label: 'Protein', unit: 'g', check: between(0, 100, 'protein')),
            NumberField(controller: _carbs, label: 'Carbohydrates', unit: 'g', check: between(0, 100, 'carbohydrates')),
            NumberField(controller: _fat, label: 'Fat', unit: 'g', check: between(0, 100, 'fat')),
            if (widget.food != null) const Note('Changes apply to new entries. Past entries keep their values.'),
          ],
        ),
      ),
      bottomNavigationBar: BottomAction(
        child: FilledButton(onPressed: _saving ? null : _save, child: const Text('Save food')),
      ),
    );
  }
}
