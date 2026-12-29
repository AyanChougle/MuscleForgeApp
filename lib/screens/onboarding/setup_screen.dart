import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../data/repositories/repos.dart';
import '../../models/profile.dart';
import '../../services/nutrition_service.dart';
import '../../widgets/common.dart';
import '../profile/target_fields.dart';

/// First run: only what the app needs to be useful.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _weight = TextEditingController();
  final _year = TextEditingController();
  final _targets = TargetControllers();
  String _unit = 'kg';
  Goal _goal = Goal.muscleGain;
  bool _edited = false, _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    _year.dispose();
    _targets.dispose();
    super.dispose();
  }

  double? get _kg {
    final v = parseNumber(_weight.text);
    return v == null ? null : (_unit == 'lb' ? v / WeightLog.lbPerKg : v);
  }

  TargetSuggestion? get _suggestion {
    final kg = _kg;
    return kg == null
        ? null
        : NutritionService.suggest(_goal, kg, birthYear: int.tryParse(_year.text));
  }

  void _refresh() {
    final s = _suggestion;
    if (!_edited && s != null) _targets.set(s.target);
    setState(() {});
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await guard(
      context,
      () => context.read<Repos>().profile.setUp(
        Profile(name: _name.text.trim(), birthYear: int.tryParse(_year.text), goal: _goal),
        _kg!,
        _unit,
        _targets.value,
        !_edited && _suggestion != null,
      ),
    );
    if (!ok && mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = _suggestion;
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: PageBody(
            children: [
              const SizedBox(height: 8),
              Text('Set up MuscleForge', style: Theme.of(context).textTheme.displaySmall),
              const Text('Everything you enter stays on this phone.'),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Your name'),
                maxLength: 40,
                validator: (v) => (v ?? '').trim().isEmpty ? 'Enter a name.' : null,
              ),
              NumberField(
                controller: _weight,
                label: 'Current weight',
                unit: _unit,
                check: (_) => between(30, 300, 'a weight in kg')(_kg),
                onChanged: (_) => _refresh(),
              ),
              ChoicePills(
                choices: const [Choice('kg', 'kg'), Choice('lb', 'lb')],
                selected: _unit,
                onChanged: (v) {
                  _unit = v;
                  _refresh();
                },
              ),
              NumberField(
                controller: _year,
                label: 'Birth year, optional',
                check: (v) => v == null && _year.text.trim().isEmpty
                    ? null
                    : between(1920, DateTime.now().year.toDouble(), 'a year')(v),
                onChanged: (_) => _refresh(),
              ),
              const SectionTitle('Your goal'),
              ChoicePills(
                choices: [for (final g in Goal.values) Choice(g, g.label)],
                selected: _goal,
                onChanged: (g) {
                  _goal = g;
                  _refresh();
                },
              ),
              const SectionTitle('Daily targets'),
              if (s != null)
                Note('${s.explanation} This is an estimate, not medical advice. Change it freely.')
              else
                const Note(
                  'Enter your own targets. If you are 18 or under, ask a doctor or dietitian what suits you.',
                ),
              TargetFields(controllers: _targets, onChanged: () => setState(() => _edited = true)),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomAction(
        child: FilledButton(onPressed: _saving ? null : _save, child: const Text('Start using MuscleForge')),
      ),
    );
  }
}
