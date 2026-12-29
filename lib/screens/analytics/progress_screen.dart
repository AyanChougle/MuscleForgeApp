import 'package:flutter/material.dart';

import '../../widgets/common.dart';
import '../training/programme_view.dart';
import '../weight/weight_view.dart';
import 'nutrition_view.dart';

enum _Tab { nutrition, weight, programme }

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  _Tab _tab = _Tab.nutrition;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Progress')),
    body: PageBody(
      children: [
        Segments(
          choices: const [
            Choice(_Tab.nutrition, 'Nutrition'),
            Choice(_Tab.weight, 'Weight'),
            Choice(_Tab.programme, 'Programme'),
          ],
          selected: _tab,
          onChanged: (t) => setState(() => _tab = t),
        ),
        switch (_tab) {
          _Tab.nutrition => const NutritionView(),
          _Tab.weight => const WeightView(),
          _Tab.programme => const ProgrammeView(),
        },
      ],
    ),
  );
}
