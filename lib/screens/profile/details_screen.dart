import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../data/repositories/repos.dart';
import '../../models/profile.dart';
import '../../widgets/common.dart';

class DetailsScreen extends StatefulWidget {
  final Profile profile;
  const DetailsScreen({super.key, required this.profile});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _year = TextEditingController(text: '${widget.profile.birthYear ?? ''}');
  late final _height = _of(widget.profile.heightCm);
  late final _goal = _of(widget.profile.goalWeightKg);
  bool _saving = false;

  static TextEditingController _of(double? v) => TextEditingController(text: v == null ? '' : trim1(v));

  @override
  void dispose() {
    for (final c in [_name, _year, _height, _goal]) {
      c.dispose();
    }
    super.dispose();
  }

  String? Function(double?) _optional(TextEditingController c, String? Function(double?) check) =>
      (v) => c.text.trim().isEmpty ? null : check(v);

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final p = widget.profile;
    final ok = await guard(
      context,
      () => context.read<Repos>().profile.save(
        Profile(
          name: _name.text.trim(),
          birthYear: int.tryParse(_year.text.trim()),
          heightCm: parseNumber(_height.text),
          goalWeightKg: parseNumber(_goal.text),
          goal: p.goal,
          addExerciseCalories: p.addExerciseCalories,
        ),
      ),
    );
    if (!mounted) return;
    ok ? Navigator.pop(context) : setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your details')),
    body: Form(
      key: _form,
      child: PageBody(
        children: [
          TextFormField(
            controller: _name,
            maxLength: 40,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: (v) => (v ?? '').trim().isEmpty ? 'Enter a name.' : null,
          ),
          NumberField(
            controller: _year,
            label: 'Birth year, optional',
            check: _optional(_year, between(1920, DateTime.now().year.toDouble(), 'a year')),
          ),
          NumberField(
            controller: _height,
            label: 'Height, optional',
            unit: 'cm',
            check: _optional(_height, between(100, 250, 'a height')),
          ),
          NumberField(
            controller: _goal,
            label: 'Goal weight, optional',
            unit: 'kg',
            check: _optional(_goal, between(30, 300, 'a weight')),
          ),
          const Note('Changing these never changes your nutrition targets.'),
        ],
      ),
    ),
    bottomNavigationBar: BottomAction(
      child: FilledButton(onPressed: _saving ? null : _save, child: const Text('Save details')),
    ),
  );
}
