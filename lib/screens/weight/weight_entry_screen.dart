import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/format.dart';
import '../../data/repositories/repos.dart';
import '../../models/profile.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class WeightEntryScreen extends StatefulWidget {
  final WeightLog? edit;
  final String unit;
  const WeightEntryScreen({super.key, this.edit, this.unit = 'kg'});

  @override
  State<WeightEntryScreen> createState() => _WeightEntryScreenState();
}

class _WeightEntryScreenState extends State<WeightEntryScreen> {
  final _form = GlobalKey<FormState>();
  late final _value = TextEditingController(text: widget.edit?.shown.toStringAsFixed(1) ?? '');
  late final _note = TextEditingController(text: widget.edit?.note ?? '');
  late String _unit = widget.edit?.unit ?? widget.unit;
  late DateTime _day = widget.edit?.day ?? dateOnly(DateTime.now());
  bool _saving = false;

  @override
  void dispose() {
    _value.dispose();
    _note.dispose();
    super.dispose();
  }

  double? get _kg {
    final v = parseNumber(_value.text);
    return v == null ? null : (_unit == 'lb' ? v / WeightLog.lbPerKg : v);
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await guard(
      context,
      () => context.read<Repos>().profile.saveWeight(
        WeightLog(
          id: widget.edit?.id,
          kg: _kg!,
          unit: _unit,
          day: _day,
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        ),
      ),
    );
    if (!mounted) return;
    ok ? Navigator.pop(context) : setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.edit == null ? 'Add measurement' : 'Edit measurement')),
    body: Form(
      key: _form,
      child: PageBody(
        children: [
          NumberField(
            controller: _value,
            label: 'Weight',
            unit: _unit,
            check: (_) => between(30, 300, 'a weight in kg')(_kg),
          ),
          ChoicePills(
            choices: const [Choice('kg', 'kg'), Choice('lb', 'lb')],
            selected: _unit,
            onChanged: (u) => setState(() => _unit = u),
          ),
          RowCard(
            children: [
              InfoRow(
                title: 'Date',
                subtitle: '${longDate(_day)} ${_day.year}',
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _day,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (d != null) setState(() => _day = d);
                },
              ),
            ],
          ),
          TextField(
            controller: _note,
            maxLength: 80,
            decoration: const InputDecoration(labelText: 'Note, optional'),
          ),
          const Panel(
            spacing: 4,
            children: [
              Text(
                'Your targets stay the same',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
              Note(
                'Saving a weight never changes your calories or protein. You can review a new suggestion in Nutrition goals.',
                color: AppTheme.onPanelMuted,
              ),
            ],
          ),
        ],
      ),
    ),
    bottomNavigationBar: BottomAction(
      child: FilledButton(onPressed: _saving ? null : _save, child: const Text('Save measurement')),
    ),
  );
}
