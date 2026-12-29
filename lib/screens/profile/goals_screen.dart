import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/format.dart';
import '../../data/repositories/repos.dart';
import '../../models/profile.dart';
import '../../services/nutrition_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/data_view.dart';
import 'target_fields.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final _form = GlobalKey<FormState>();
  final _targets = TargetControllers();
  Profile? _profile;
  double? _kg;
  Nutrients? _current;
  Goal _goal = Goal.muscleGain;
  bool _extra = false, _applied = false, _saving = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = context.read<Repos>().profile;
    try {
      final p = await r.load();
      final t = await r.targetFor(dateOnly(DateTime.now()));
      final w = await r.weights();
      if (!mounted) return;
      setState(() {
        _error = null;
        _profile = p;
        _current = t;
        _kg = w.firstOrNull?.kg;
        _goal = p!.goal;
        _extra = p.addExerciseCalories;
        _targets.set(t);
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  void dispose() {
    _targets.dispose();
    super.dispose();
  }

  Future<void> _review(TargetSuggestion s) async {
    final c = _current!, n = s.target;
    String line(String l, double a, double b, String u) => '$l: ${whole(a)} to ${whole(b)} $u';
    final ok = await confirm(context, 'Use these targets?', [
      line('Calories', c.calories, n.calories, 'kcal'),
      line('Protein', c.protein, n.protein, 'g'),
      line('Carbohydrates', c.carbs, n.carbs, 'g'),
      line('Fat', c.fat, n.fat, 'g'),
      '',
      'Nothing is saved until you tap Save targets.',
    ].join('\n'), 'Fill them in');
    if (ok && mounted) {
      setState(() {
        _targets.set(n);
        _applied = true;
      });
    }
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final r = context.read<Repos>().profile;
    final p = _profile!;
    final ok = await guard(context, () async {
      await r.save(
        Profile(
          name: p.name,
          birthYear: p.birthYear,
          heightCm: p.heightCm,
          goalWeightKg: p.goalWeightKg,
          goal: _goal,
          addExerciseCalories: _extra,
        ),
      );
      await r.saveTarget(_targets.value, accepted: _applied);
    });
    if (!mounted) return;
    ok ? Navigator.pop(context) : setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final kg = _kg;
    final s = kg == null || _profile == null
        ? null
        : NutritionService.suggest(_goal, kg, birthYear: _profile!.birthYear);
    return Scaffold(
      appBar: AppBar(title: const Text('Nutrition goals')),
      body: _error != null
          ? PageBody(
              children: [
                ErrorCard(title: 'Goals could not be loaded', message: 'Nothing was changed.', onRetry: _load),
              ],
            )
          : _profile == null
          ? const LoadingBlocks()
          : Form(
              key: _form,
              child: PageBody(
                children: [
                  ChoicePills(
                    choices: [for (final g in Goal.values) Choice(g, g.label)],
                    selected: _goal,
                    onChanged: (g) => setState(() => _goal = g),
                  ),
                  const SectionTitle('Your targets'),
                  TargetFields(controllers: _targets, onChanged: () => setState(() => _applied = false)),
                  if (s != null)
                    Panel(
                      spacing: 8,
                      children: [
                        const Note('Suggestion for this goal', color: AppTheme.onPanelMuted),
                        Text(
                          '${whole(s.target.calories)} kcal, ${whole(s.target.protein)} g protein',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                        ),
                        Note(s.explanation, color: AppTheme.onPanelMuted),
                        const Note(
                          'This is an estimate, not medical advice. It changes nothing unless you apply it.',
                          color: AppTheme.onPanelMuted,
                        ),
                        FilledButton(onPressed: () => _review(s), child: const Text('Review suggestion')),
                      ],
                    )
                  else if (_goal != Goal.custom)
                    const Note(
                      'No suggestion is shown for this profile. If you are 18 or under, ask a doctor or dietitian what suits you.',
                    ),
                  RowCard(
                    children: [
                      InfoRow(
                        title: 'Add exercise calories',
                        subtitle: _extra
                            ? 'On. Training raises that day\'s calorie target by a rough estimate.'
                            : 'Off. Training does not raise your food target.',
                        trailing: Switch(value: _extra, onChanged: (v) => setState(() => _extra = v)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
      bottomNavigationBar: _profile == null
          ? null
          : BottomAction(
              note: 'New targets apply from today. Earlier days keep the targets they had.',
              child: FilledButton(onPressed: _saving ? null : _save, child: const Text('Save targets')),
            ),
    );
  }
}
