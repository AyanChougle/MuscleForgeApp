import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/dates.dart';
import '../../data/repositories/repos.dart';
import '../../models/food.dart';
import '../../models/food_log.dart';
import '../../services/meal_parser.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'food_log_screen.dart';
import 'review.dart';

class VoiceScreen extends StatefulWidget {
  final MealType? meal;
  final DateTime? day;
  const VoiceScreen({super.key, this.meal, this.day});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  final _speech = SpeechToText();
  final _text = TextEditingController();
  late MealType _meal = widget.meal ?? MealType.forTime(DateTime.now());
  bool _listening = false, _saving = false;
  String? _problem;
  List<ReviewItem> _items = [];

  @override
  void dispose() {
    _speech.cancel();
    _text.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_listening) {
      await _speech.stop();
      return;
    }
    setState(() {
      _problem = null;
      _items = [];
    });
    try {
      final ok = await _speech.initialize(
        onStatus: (s) {
          if (!mounted) return;
          final on = s == SpeechToText.listeningStatus;
          if (_listening && !on && _text.text.trim().isNotEmpty) _read();
          setState(() => _listening = on);
        },
        onError: (e) {
          if (!mounted) return;
          setState(() {
            _listening = false;
            _problem = e.errorMsg.contains('network')
                ? 'Your phone needs a connection for speech. You can type the meal instead.'
                : 'Nothing was heard clearly. Try again, or type the meal.';
          });
        },
      );
      if (!mounted) return;
      if (!ok) {
        setState(
          () => _problem =
              'Speech is not available. Allow the microphone in your phone settings, or type the meal.',
        );
        return;
      }
      _text.clear();
      await _speech.listen(
        onResult: (r) {
          if (mounted) setState(() => _text.text = r.recognizedWords);
        },
        listenOptions: SpeechListenOptions(
          listenFor: const Duration(seconds: 45),
          pauseFor: const Duration(seconds: 4),
        ),
      );
    } catch (_) {
      if (mounted) setState(() => _problem = 'Speech could not start. Type the meal instead.');
    }
  }

  Future<void> _read() async {
    final repos = context.read<Repos>();
    final foods = await repos.foods.search(limit: 5000);
    final items = <ReviewItem>[];
    for (final p in parseMeal(_text.text)) {
      final matches = matchFoods(p.name, foods);
      final food = matches.length == 1 ? matches.single : null;
      final units = food == null ? const <ServingUnit>[] : await repos.foods.units(food.id!);
      // "Two chapatis" means pieces. Any other missing unit is left to the user.
      final unit = p.unit ?? 'piece';
      double? per;
      var typical = false;
      for (final u in units) {
        if (u.label == unit) {
          per = u.grams;
          typical = u.typical;
        }
      }
      final known = p.unit != null || per != null || food == null;
      items.add(
        ReviewItem(
          heard: p.heard,
          candidates: matches,
          food: food,
          quantity: known ? p.quantity : null,
          unit: known ? unit : 'g',
          gramsPerUnit: per,
        )..typicalUnit = typical,
      );
    }
    if (!mounted) return;
    setState(() {
      _items = items;
      _problem = items.isEmpty ? 'No food was found in that. Try "two chapatis and 150 grams paneer".' : null;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final day = widget.day ?? dateOnly(DateTime.now());
    final done = _items.where((i) => i.confirmed).toList();
    final ok = await guard(
      context,
      () => context.read<Repos>().logs.addAll([
        for (final i in done) i.toLog(_meal, day, InputMethod.voice),
      ]),
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (ok) _items = _items.where((i) => !i.confirmed).toList();
    });
    if (ok) {
      toast(context, 'Added to ${_meal.label.toLowerCase()}');
      if (_items.isEmpty) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Voice log')),
    body: PageBody(
      children: [
        Panel(
          children: [
            Text(
              _listening ? 'Listening' : 'Say what you ate',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            Text(
              _text.text.isEmpty
                  ? 'For example: two chapatis, one bowl dal and 150 grams paneer.'
                  : _text.text,
              style: TextStyle(
                fontSize: 17,
                color: _text.text.isEmpty ? AppTheme.onPanelMuted : AppTheme.onPanel,
              ),
            ),
            FilledButton.icon(
              onPressed: _toggle,
              icon: Icon(_listening ? Icons.stop : Icons.mic),
              label: Text(_listening ? 'Stop' : 'Start speaking'),
            ),
            const Note(
              "Your phone's speech service turns this into text. It may use the internet.",
              color: AppTheme.onPanelMuted,
            ),
          ],
        ),
        if (_problem != null) Text(_problem!),
        TextField(
          controller: _text,
          enabled: !_listening,
          minLines: 1,
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'Or type and correct it here'),
          onChanged: (_) => setState(() {}),
        ),
        OutlinedButton(
          onPressed: _listening || _text.text.trim().isEmpty ? null : _read,
          child: const Text('Find foods'),
        ),
        if (_items.isNotEmpty) ...[
          const SectionTitle('Adding to'),
          MealPills(selected: _meal, onChanged: (m) => setState(() => _meal = m)),
          SectionTitle('Check each food', note: '${_items.length} found'),
          for (final i in _items)
            ReviewCard(
              key: ObjectKey(i),
              item: i,
              onChanged: () => setState(() {}),
              onRemove: () => setState(() => _items = _items.where((x) => x != i).toList()),
            ),
        ],
      ],
    ),
    bottomNavigationBar: _items.isEmpty
        ? null
        : ReviewAction(items: _items, onSave: _saving ? null : _save),
  );
}
