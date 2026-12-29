import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/dates.dart';
import '../core/format.dart';
import '../core/ids.dart';
import '../data/nutrition_data.dart';
import '../data/repositories/repos.dart';
import '../models/food_log.dart';
import '../models/meal.dart';
import '../services/nutrition_service.dart';
import '../widgets/common.dart';
import '../widgets/data_view.dart';

/// Weekly meal plan, meal library and nutrition science.
class NutritionScreen extends StatelessWidget {
  final int initialTab;
  const NutritionScreen({super.key, this.initialTab = 0});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    initialIndex: initialTab,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Plans and learning'),
        bottom: const TabBar(
          tabs: [Tab(text: 'Meal plan'), Tab(text: 'Library'), Tab(text: 'Science')],
        ),
      ),
      body: const TabBarView(children: [_Plan(), _Library(), _Science()]),
    ),
  );
}

class _Plan extends StatefulWidget {
  const _Plan();

  @override
  State<_Plan> createState() => _PlanState();
}

class _PlanState extends State<_Plan> {
  int _day = DateTime.now().weekday - 1;

  @override
  Widget build(BuildContext context) {
    final plan = weeklyMealPlan[_day];
    return PageBody(
      children: [
        ChoicePills(
          choices: [
            for (final (i, d) in weeklyMealPlan.indexed) Choice(i, d.day.substring(0, 3)),
          ],
          selected: _day,
          onChanged: (d) => setState(() => _day = d),
        ),
        DataView(
          load: (r) => r.profile.targetFor(dateOnly(DateTime.now())),
          builder: (context, t) => Panel(
            children: [
              Reading(
                label: '${plan.day} plan',
                value: whole(plan.totalCalories),
                unit: 'kcal',
                right: '${whole(plan.totalProtein)} g protein',
                rightMuted: 'Your target: ${whole(t.calories)} kcal, ${whole(t.protein)} g',
              ),
            ],
          ),
        ),
        for (final m in plan.meals) MealCard(m),
        const Note('This is a sample plan. Costs are rough estimates in US dollars.'),
      ],
    );
  }
}

class _Library extends StatelessWidget {
  const _Library();

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      for (final (type, title) in const [
        ('breakfast', 'Breakfast'),
        ('lunch', 'Lunch'),
        ('snack', 'Snacks'),
        ('dinner', 'Dinner'),
      ]) ...[
        SectionTitle(title),
        for (final m in mealLibrary.where((m) => m.mealType == type)) MealCard(m),
      ],
    ],
  );
}

class _Science extends StatelessWidget {
  const _Science();

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      for (final p in nutritionPrinciples)
        AppCard(
          children: [
            SectionTitle(p['title']!),
            Text(p['description']!),
            Text(p['tip']!, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      const Note('General information, not medical advice.'),
    ],
  );
}

class MealCard extends StatelessWidget {
  final Meal meal;
  const MealCard(this.meal, {super.key});

  Future<void> _log(BuildContext context) async {
    final now = DateTime.now();
    final type = MealType.of(meal.mealType);
    final ok = await guard(
      context,
      () => context.read<Repos>().logs.add(
        FoodLog(
          clientId: newId(),
          name: meal.name,
          quantity: 1,
          unit: 'meal',
          nutrients: Nutrients(meal.calories.toDouble(), meal.proteinG, meal.carbsG, meal.fatG),
          meal: type,
          day: dateOnly(now),
          loggedAt: now,
        ),
      ),
    );
    if (ok && context.mounted) {
      toast(context, "${meal.name} added to today's ${type.label.toLowerCase()}");
    }
  }

  @override
  Widget build(BuildContext context) {
    const bold = TextStyle(fontWeight: FontWeight.w600);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        leading: ExcludeSemantics(child: Text(meal.emoji, style: const TextStyle(fontSize: 28))),
        title: Text(meal.name, style: bold),
        subtitle: Note(
          '${meal.calories} kcal, ${whole(meal.proteinG)} g protein, ${meal.prepMinutes} min, '
          'about \$${meal.estimatedCost.toStringAsFixed(2)}',
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Ingredients', style: bold),
          for (final i in meal.ingredients) Text('${i.name}, ${i.amount}'),
          const SizedBox(height: 12),
          const Text('Steps', style: bold),
          for (final (i, s) in meal.instructions.indexed) Text('${i + 1}. $s'),
          const SizedBox(height: 12),
          const Text('Why it helps', style: bold),
          Text(meal.whyItHelps),
          const SizedBox(height: 14),
          FilledButton(onPressed: () => _log(context), child: const Text('Log this meal today')),
        ],
      ),
    );
  }
}
