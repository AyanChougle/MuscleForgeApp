import 'package:flutter/material.dart';

import '../../widgets/common.dart';

class AccuracyScreen extends StatelessWidget {
  const AccuracyScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Calorie accuracy')),
    body: const PageBody(
      children: [
        Text(
          'No app can know the exact calories in home-cooked food. Two plates of the same biryani can differ by hundreds. '
          'MuscleForge shows a likely range instead of pretending.',
        ),
        SectionTitle('What changes the number most'),
        RowCard(
          children: [
            InfoRow(
              title: 'Oil and ghee',
              subtitle: 'One tablespoon is about 120 kcal. Pick little oil, usual or rich for each dish.',
            ),
            InfoRow(
              title: 'Portion size',
              subtitle: 'A plate can hold 250 g or 450 g. Weigh your plate, katori or dosa once and the app remembers it.',
            ),
            InfoRow(
              title: 'The recipe',
              subtitle: 'More rice or more meat changes everything. Build your own recipe for dishes you eat often.',
            ),
          ],
        ),
        SectionTitle('From roughest to closest'),
        RowCard(
          children: [
            InfoRow(title: 'Photo estimate', subtitle: 'Often 30% or more off'),
            InfoRow(title: 'Typical plate or katori', subtitle: 'About 20 to 30% off for cooked dishes'),
            InfoRow(title: 'Weighed, typical dish', subtitle: 'About 15 to 25% off, because recipes vary'),
            InfoRow(title: 'Your own recipe, weighed', subtitle: 'About 10% off'),
          ],
        ),
        SectionTitle('How the app corrects itself'),
        Text(
          'The scale counts everything, including oil that was missed. After two weeks of finished days and four weigh-ins, '
          'the calorie check in Progress compares your log with your weight trend. '
          'If you always log 10% low, it still finds the target that works for you.',
        ),
        Note('These percentages are estimates used by the app, not lab measurements.'),
      ],
    ),
  );
}
