import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../services/nutrition_service.dart';
import '../../widgets/common.dart';

class TargetControllers {
  final calories = TextEditingController();
  final protein = TextEditingController();
  final carbs = TextEditingController();
  final fat = TextEditingController();

  void set(Nutrients t) {
    calories.text = trim1(t.calories);
    protein.text = trim1(t.protein);
    carbs.text = trim1(t.carbs);
    fat.text = trim1(t.fat);
  }

  Nutrients get value => Nutrients(
    parseNumber(calories.text) ?? 0,
    parseNumber(protein.text) ?? 0,
    parseNumber(carbs.text) ?? 0,
    parseNumber(fat.text) ?? 0,
  );

  void dispose() {
    calories.dispose();
    protein.dispose();
    carbs.dispose();
    fat.dispose();
  }
}

class TargetFields extends StatelessWidget {
  final TargetControllers controllers;
  final VoidCallback onChanged;
  const TargetFields({super.key, required this.controllers, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = controllers.value;
    void changed(String _) => onChanged();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        NumberField(
          controller: controllers.calories,
          label: 'Calories',
          unit: 'kcal',
          check: between(1000, 8000, 'calories'),
          onChanged: changed,
        ),
        NumberField(
          controller: controllers.protein,
          label: 'Protein',
          unit: 'g',
          check: between(20, 500, 'protein'),
          onChanged: changed,
        ),
        NumberField(
          controller: controllers.carbs,
          label: 'Carbohydrates',
          unit: 'g',
          check: between(0, 1200, 'carbohydrates'),
          onChanged: changed,
        ),
        NumberField(
          controller: controllers.fat,
          label: 'Fat',
          unit: 'g',
          check: between(10, 400, 'fat'),
          onChanged: changed,
        ),
        if (t.calories > 0 && t.macroCalories > 0)
          Text(
            NutritionService.macrosConflict(t)
                ? 'These macros add up to ${whole(t.macroCalories)} kcal, not ${whole(t.calories)}. '
                      'You can still save, but one of the targets will be missed.'
                : 'These macros add up to ${whole(t.macroCalories)} kcal, in line with your calorie target.',
          ),
      ],
    );
  }
}
