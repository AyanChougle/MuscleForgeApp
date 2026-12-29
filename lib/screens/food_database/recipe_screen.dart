import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../data/repositories/repos.dart';
import '../../models/food.dart';
import '../../services/nutrition_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../food_logging/food_detail_screen.dart';
import 'food_database_screen.dart';

class RecipeScreen extends StatefulWidget {
  final Recipe? recipe;
  const RecipeScreen({super.key, this.recipe});

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.recipe?.name ?? '');
  late final _weight = TextEditingController(
    text: widget.recipe == null ? '' : trim1(widget.recipe!.cookedWeight),
  );
  late final _servings = TextEditingController(
    text: widget.recipe == null ? '' : trim1(widget.recipe!.servings),
  );
  late List<RecipeIngredient> _items = [...?widget.recipe?.ingredients];
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    _servings.dispose();
    super.dispose();
  }

  Recipe get _recipe => Recipe(
    id: widget.recipe?.id,
    name: _name.text.trim(),
    cookedWeight: parseNumber(_weight.text) ?? 0,
    servings: parseNumber(_servings.text) ?? 0,
    ingredients: _items,
  );

  Future<void> _add() async {
    final f = await open<Food>(context, const FoodDatabaseScreen(pick: true));
    if (f == null || !mounted) return;
    if (f.recipeId != null && f.recipeId == widget.recipe?.id) {
      toast(context, 'A recipe cannot contain itself.');
      return;
    }
    final g = await askGrams(context, 'How much ${f.name}?', help: 'Weight before cooking, as it goes in.');
    if (g != null && mounted) setState(() => _items = [..._items, RecipeIngredient(f, g)]);
  }

  Future<void> _change(int i) async {
    final g = await askGrams(context, 'How much ${_items[i].food.name}?');
    if (g != null && mounted) {
      setState(() => _items = [..._items]..[i] = RecipeIngredient(_items[i].food, g));
    }
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    if (_items.isEmpty) {
      toast(context, 'Add at least one ingredient.');
      return;
    }
    setState(() => _saving = true);
    final ok = await guard(context, () => context.read<Repos>().foods.saveRecipe(_recipe));
    if (!mounted) return;
    if (ok) {
      toast(context, 'Recipe saved. Find it by name when you log food.');
      Navigator.pop(context);
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _recipe;
    final ready = r.cookedWeight > 0 && r.servings > 0 && _items.isNotEmpty;
    final serving = ready ? r.per100g.forGrams(r.servingGrams) : Nutrients.zero;
    void refresh(String _) => setState(() {});
    return Scaffold(
      appBar: AppBar(title: Text(widget.recipe == null ? 'New recipe' : 'Edit recipe')),
      body: Form(
        key: _form,
        child: PageBody(
          children: [
            TextFormField(
              controller: _name,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Recipe name'),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Enter a name.' : null,
            ),
            SectionTitle('Ingredients', note: '${whole(r.total.calories)} kcal in total'),
            if (_items.isNotEmpty)
              RowCard(
                children: [
                  for (final (i, x) in _items.indexed)
                    InfoRow(
                      title: x.food.name,
                      subtitle: '${trim1(x.grams)} g',
                      onTap: () => _change(i),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Amount(x.nutrients.calories),
                          IconButton(
                            tooltip: 'Remove ${x.food.name}',
                            onPressed: () => setState(() => _items = [..._items]..removeAt(i)),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            OutlinedButton.icon(
              onPressed: _add,
              icon: const Icon(Icons.add),
              label: const Text('Add ingredient'),
            ),
            NumberField(
              controller: _weight,
              label: 'Cooked weight',
              unit: 'g',
              check: between(10, 50000, 'a weight'),
              onChanged: refresh,
            ),
            NumberField(
              controller: _servings,
              label: 'Servings',
              check: between(0.5, 100, 'servings'),
              onChanged: refresh,
            ),
            const Note(
              'Weigh the finished pot. Water changes the weight, so the cooked weight decides what one portion contains.',
            ),
            if (ready)
              Panel(
                children: [
                  Reading(
                    label: 'One serving, ${whole(r.servingGrams)} g',
                    value: whole(serving.calories),
                    unit: 'kcal',
                    rightMuted: '${whole(r.per100g.calories)} kcal per 100 g',
                  ),
                  Note(
                    '${trim1(serving.protein)} g protein, ${trim1(serving.carbs)} g carbs, ${trim1(serving.fat)} g fat',
                    color: AppTheme.onPanelMuted,
                  ),
                ],
              ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAction(
        child: FilledButton(onPressed: _saving ? null : _save, child: const Text('Save recipe')),
      ),
    );
  }
}
