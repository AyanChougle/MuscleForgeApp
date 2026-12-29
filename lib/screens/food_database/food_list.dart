import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/repositories/food_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../models/food.dart';
import '../../widgets/common.dart';
import '../../widgets/data_view.dart';
import 'custom_food_screen.dart';

class FoodList extends StatelessWidget {
  final String query;
  final String? category;
  final FoodFilter filter;
  final int limit;
  final ValueChanged<Food> onTap;
  const FoodList({
    super.key,
    this.query = '',
    this.category,
    this.filter = FoodFilter.all,
    this.limit = 200,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => DataView(
    deps: (query, category, filter),
    load: (r) async => r.foods.search(
      query: query,
      category: category,
      filter: filter,
      limit: limit,
      hiddenCategories: hiddenCategoriesFor((await r.profile.settings())['diet']),
    ),
    builder: (context, foods) => foods.isEmpty
        ? EmptyCard(
            title: query.trim().isEmpty ? 'Nothing here yet' : 'No match for "${query.trim()}"',
            message: switch (filter) {
              FoodFilter.favourites => 'Tap the star on any food to keep it here.',
              FoodFilter.recipes => 'Build a recipe for dishes you cook often.',
              _ => 'Try a shorter word, or add the food yourself.',
            },
            action: filter == FoodFilter.all || filter == FoodFilter.mine ? 'Create custom food' : null,
            onAction: () => open<void>(context, CustomFoodScreen(name: query.trim())),
          )
        : RowCard(
            children: [
              for (final f in foods)
                InfoRow(
                  title: f.name,
                  subtitle: '${trim1(f.per100g.protein)} g protein per 100 ${f.isLiquid ? 'ml' : 'g'}',
                  onTap: () => onTap(f),
                  trailing: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 4,
                    children: [
                      Amount(f.per100g.calories),
                      StatusTag(
                        f.recipeId != null ? 'Your recipe' : f.quality.label,
                        dashed: f.quality == FoodQuality.typical,
                      ),
                    ],
                  ),
                ),
            ],
          ),
  );
}
