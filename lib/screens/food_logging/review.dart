import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/ids.dart';
import '../../data/repositories/repos.dart';
import '../../models/food.dart';
import '../../models/food_log.dart';
import '../../services/calorie_range.dart';
import '../../services/nutrition_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../food_database/food_database_screen.dart';
import 'food_detail_screen.dart';

/// One heard or recognised food waiting for the user's confirmation.
class ReviewItem {
  final String clientId = newId();
  final String heard;
  final List<Food> candidates;
  Food? food;
  double? quantity;
  String unit;
  double? gramsPerUnit;
  bool typicalUnit = false;
  final double? confidence;
  final int level;
  bool confirmed = false;

  ReviewItem({
    required this.heard,
    this.candidates = const [],
    this.food,
    this.quantity,
    this.unit = 'g',
    this.gramsPerUnit,
    this.confidence,
    this.level = 0,
  });

  bool get _direct => unit == 'g' || unit == 'ml';
  double? get grams {
    final q = quantity;
    if (q == null || q <= 0) return null;
    if (_direct) return q;
    final g = gramsPerUnit;
    return g == null ? null : q * g;
  }

  bool get ready => food != null && grams != null;
  Nutrients get nutrients => ready ? food!.per100g.forGrams(grams!) : Nutrients.zero;

  FoodLog toLog(MealType meal, DateTime day, InputMethod method) => FoodLog(
    clientId: clientId,
    foodId: food!.id,
    name: food!.name,
    quantity: quantity!,
    unit: unit,
    grams: grams,
    nutrients: nutrients,
    meal: meal,
    day: day,
    loggedAt: DateTime.now(),
    method: method,
    status: method == InputMethod.photo
        ? EstimationStatus.estimateConfirmed
        : EstimationStatus.userEntered,
    confidence: confidence,
    caloriesLow: _range(method).low,
    caloriesHigh: _range(method).high,
  );

  CalorieRange _range(InputMethod method) => CalorieRange.forFood(
    food!,
    nutrients.calories,
    method == InputMethod.photo
        ? PortionSource.photo
        : _direct
        ? PortionSource.weighed
        : typicalUnit
        ? PortionSource.typicalUnit
        : PortionSource.ownUnit,
    Cooking.usual,
  );
}

class ConfidenceMeter extends StatelessWidget {
  final int level;
  const ConfidenceMeter(this.level, {super.key});

  @override
  Widget build(BuildContext context) {
    final word = const ['', 'Low', 'Medium', 'High'][level];
    return Semantics(
      label: '$word confidence',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 3,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              width: 6,
              height: 8 + i * 5,
              decoration: BoxDecoration(
                color: i < level ? AppTheme.textPrimary : null,
                border: Border.all(color: i < level ? AppTheme.textPrimary : AppTheme.outline),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          const SizedBox(width: 2),
          Text(word, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}

class ReviewCard extends StatelessWidget {
  final ReviewItem item;
  final VoidCallback onChanged, onRemove;
  const ReviewCard({
    super.key,
    required this.item,
    required this.onChanged,
    required this.onRemove,
  });

  Future<void> _pickFood(BuildContext context, [Food? f]) async {
    final food = f ?? await open<Food>(context, const FoodDatabaseScreen(pick: true));
    if (food == null || !context.mounted) return;
    item
      ..food = food
      ..confirmed = false
      ..gramsPerUnit = null;
    if (!item._direct) {
      final units = await context.read<Repos>().foods.units(food.id!);
      for (final u in units) {
        if (u.label == item.unit) {
          item
            ..gramsPerUnit = u.grams
            ..typicalUnit = u.typical;
        }
      }
    }
    onChanged();
  }

  Future<void> _amount(BuildContext context) async {
    final food = item.food!;
    if (item.quantity != null && !item._direct && item.gramsPerUnit == null) {
      final g = await askGrams(
        context,
        'How heavy is one ${item.unit}?',
        help: 'Weigh one ${item.unit} of ${food.name}. It will be remembered.',
      );
      if (g == null || !context.mounted) return;
      if (!await guard(
        context,
        () => context.read<Repos>().foods.saveUnit(food.id!, ServingUnit(item.unit, g)),
      )) {
        return;
      }
      item
        ..gramsPerUnit = g
        ..typicalUnit = false;
    } else {
      final g = await askGrams(context, 'How much ${food.name}?');
      if (g == null) return;
      item
        ..quantity = g
        ..unit = 'g'
        ..gramsPerUnit = null;
    }
    item.confirmed = false;
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final food = item.food;
    final q = item.quantity;
    final portion = item.ready ? portionText(q!, item.unit, item.grams) : null;
    final card = AppCard(
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food?.name ?? item.heard,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  Note(portion ?? 'From: ${item.heard}'),
                  if (item.ready && item.typicalUnit && !item._direct)
                    Note('Uses a typical ${item.unit}. Tap Edit amount if yours differs.'),
                ],
              ),
            ),
            if (item.ready) Amount(item.nutrients.calories, approximate: item.level > 0),
            IconButton(
              tooltip: 'Remove ${food?.name ?? item.heard}',
              onPressed: onRemove,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        if (item.level > 0) Align(alignment: Alignment.centerLeft, child: ConfidenceMeter(item.level)),
        if (food == null) ...[
          Text(item.candidates.isEmpty ? 'This food was not found.' : 'Which one was it?'),
          if (item.candidates.isNotEmpty)
            ChoicePills<Food>(
              choices: [for (final f in item.candidates.take(6)) Choice(f, f.name)],
              selected: null,
              onChanged: (f) => _pickFood(context, f),
            ),
          OutlinedButton(
            onPressed: () => _pickFood(context),
            child: const Text('Choose from all foods'),
          ),
        ] else if (!item.ready)
          FilledButton(
            onPressed: () => _amount(context),
            child: Text(
              q == null || item._direct ? 'Enter the amount' : 'Set the weight of one ${item.unit}',
            ),
          )
        else ...[
          Wrap(
            spacing: 4,
            children: [
              TextButton(onPressed: () => _amount(context), child: const Text('Edit amount')),
              TextButton(onPressed: () => _pickFood(context), child: const Text('Change food')),
            ],
          ),
          if (item.confirmed)
            ElevatedButton.icon(
              onPressed: () {
                item.confirmed = false;
                onChanged();
              },
              icon: const Icon(Icons.check),
              label: const Text('Confirmed'),
            )
          else
            FilledButton(
              onPressed: () {
                item.confirmed = true;
                onChanged();
              },
              child: const Text('Confirm'),
            ),
        ],
      ],
    );
    return item.confirmed ? card : DashedBox(child: card);
  }
}

/// Bottom button that saves confirmed items only.
class ReviewAction extends StatelessWidget {
  final List<ReviewItem> items;
  final VoidCallback? onSave;
  const ReviewAction({super.key, required this.items, required this.onSave});

  @override
  Widget build(BuildContext context) {
    final n = items.where((i) => i.confirmed).length;
    final left = items.length - n;
    return BottomAction(
      note: left > 0 ? 'Only confirmed foods are added. $left still to check.' : null,
      child: FilledButton(
        onPressed: n == 0 ? null : onSave,
        child: Text(n == 0 ? 'Confirm a food to add it' : 'Add $n confirmed ${n == 1 ? 'food' : 'foods'}'),
      ),
    );
  }
}
