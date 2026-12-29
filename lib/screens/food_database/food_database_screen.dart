import 'package:flutter/material.dart';

import '../../data/repositories/food_repository.dart';
import '../../models/food.dart';
import '../../models/food_log.dart';
import '../../widgets/common.dart';
import '../food_logging/food_detail_screen.dart';
import 'custom_food_screen.dart';
import 'food_list.dart';
import 'recipe_screen.dart';

class FoodDatabaseScreen extends StatefulWidget {
  /// Return the tapped food instead of opening it.
  final bool pick;
  final MealType? meal;
  final DateTime? day;
  const FoodDatabaseScreen({super.key, this.pick = false, this.meal, this.day});

  @override
  State<FoodDatabaseScreen> createState() => _FoodDatabaseScreenState();
}

class _FoodDatabaseScreenState extends State<FoodDatabaseScreen> {
  String _query = '';
  String? _category;
  FoodFilter _filter = FoodFilter.all;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.pick ? 'Choose a food' : 'Food database')),
    body: PageBody(
      children: [
        TextField(
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Search dal, paneer, poha',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        ChoicePills(
          choices: const [
            Choice(FoodFilter.all, 'All'),
            Choice(FoodFilter.favourites, 'Favourites'),
            Choice(FoodFilter.mine, 'My foods'),
            Choice(FoodFilter.recipes, 'Recipes'),
          ],
          selected: _filter,
          onChanged: (f) => setState(() => _filter = f),
        ),
        DropdownButtonFormField<String?>(
          initialValue: _category,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Category'),
          items: [
            const DropdownMenuItem(child: Text('All categories')),
            for (final c in foodCategories) DropdownMenuItem(value: c, child: Text(c)),
          ],
          onChanged: (v) => setState(() => _category = v),
        ),
        const SectionTitle('Foods', note: 'per 100 g or ml'),
        FoodList(
          query: _query,
          category: _category,
          filter: _filter,
          onTap: (f) => widget.pick
              ? Navigator.pop(context, f)
              : open<void>(context, FoodDetailScreen(food: f, meal: widget.meal, day: widget.day)),
        ),
        const Note(
          'Typical values are averages. Oil and quantities at home can change them a lot, '
          'so build your own recipe for dishes you eat often.',
        ),
        if (!widget.pick) ...[
          FilledButton.icon(
            onPressed: () => open<void>(context, const RecipeScreen()),
            icon: const Icon(Icons.add),
            label: const Text('Build a recipe'),
          ),
          OutlinedButton(
            onPressed: () => open<void>(context, const CustomFoodScreen()),
            child: const Text('Create custom food'),
          ),
        ],
      ],
    ),
  );
}
