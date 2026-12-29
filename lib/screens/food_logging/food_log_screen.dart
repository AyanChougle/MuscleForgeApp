import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/format.dart';
import '../../core/ids.dart';
import '../../data/repositories/repos.dart';
import '../../models/food_log.dart';
import '../../widgets/common.dart';
import '../../widgets/data_view.dart';
import '../food_database/custom_food_screen.dart';
import '../food_database/food_database_screen.dart';
import '../food_database/food_list.dart';
import 'food_detail_screen.dart';
import 'photo_screen.dart';
import 'voice_screen.dart';

class MealPills extends StatelessWidget {
  final MealType selected;
  final ValueChanged<MealType> onChanged;
  const MealPills({super.key, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) => ChoicePills(
    choices: [
      for (final m in MealType.values) Choice(m, m == MealType.snack ? 'Snack' : m.label),
    ],
    selected: selected,
    onChanged: onChanged,
  );
}

class FoodLogScreen extends StatefulWidget {
  final MealType? meal;
  final DateTime? day;
  const FoodLogScreen({super.key, this.meal, this.day});

  @override
  State<FoodLogScreen> createState() => _FoodLogScreenState();
}

class _FoodLogScreenState extends State<FoodLogScreen> {
  late MealType _meal = widget.meal ?? MealType.forTime(DateTime.now());
  late final DateTime _day = widget.day ?? dateOnly(DateTime.now());
  String _query = '';
  bool _busy = false;

  bool get _isToday => DateUtils.isSameDay(_day, DateTime.now());

  Future<void> _repeat(FoodLog l) async {
    if (_busy) return;
    _busy = true;
    final repos = context.read<Repos>();
    final id = newId();
    final ok = await guard(
      context,
      () => repos.logs.add(
        FoodLog(
          clientId: id,
          foodId: l.foodId,
          name: l.name,
          quantity: l.quantity,
          unit: l.unit,
          grams: l.grams,
          nutrients: l.nutrients,
          meal: _meal,
          day: _day,
          loggedAt: DateTime.now(),
          status: l.status,
        ),
      ),
    );
    _busy = false;
    if (ok && mounted) {
      toast(
        context,
        '${l.name} added to ${_meal.label.toLowerCase()}',
        action: 'Undo',
        onAction: () async {
          final saved = (await repos.logs.forDay(_day)).where((x) => x.clientId == id);
          if (saved.isNotEmpty) await repos.logs.delete(saved.first.id!);
        },
      );
    }
  }

  Widget _logRow(FoodLog l) => InfoRow(
    title: l.name,
    subtitle: '${l.portion}, ${whole(l.nutrients.protein)} g protein',
    onTap: () async {
      final food = await context.read<Repos>().foods.byId(l.foodId!);
      if (food != null && mounted) {
        await open<void>(context, FoodDetailScreen(food: food, meal: _meal, day: _day));
      }
    },
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Amount(l.nutrients.calories),
        IconButton.filled(
          tooltip: 'Add ${l.name}, ${l.portion}',
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.secondary,
            foregroundColor: Theme.of(context).colorScheme.onSecondary,
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () => _repeat(l),
          icon: const Icon(Icons.add),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Log your food')),
    body: PageBody(
      children: [
        TextField(
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Search dal, paneer, poha',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        SectionTitle('Adding to', note: _isToday ? null : longDate(_day)),
        MealPills(selected: _meal, onChanged: (m) => setState(() => _meal = m)),
        if (_query.trim().isNotEmpty)
          FoodList(
            query: _query,
            limit: 40,
            onTap: (f) =>
                open<void>(context, FoodDetailScreen(food: f, meal: _meal, day: _day)),
          )
        else ...[
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => open<void>(context, VoiceScreen(meal: _meal, day: _day)),
                  icon: const Icon(Icons.mic_none),
                  label: const Text('Speak meal'),
                ),
              ),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => open<void>(context, PhotoScreen(meal: _meal, day: _day)),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Scan photo'),
                ),
              ),
            ],
          ),
          DataView(
            load: (r) async => (await r.logs.recent(), await r.logs.frequent()),
            builder: (context, d) {
              final (recent, frequent) = d;
              if (recent.isEmpty) {
                return const EmptyCard(
                  title: 'Your recent foods will appear here',
                  message: 'Search for a food above. After that you can add it again in one tap.',
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  const SectionTitle('Recent'),
                  RowCard(children: [for (final l in recent) _logRow(l)]),
                  if (frequent.isNotEmpty) ...[
                    const SectionTitle('Logged often'),
                    RowCard(children: [for (final l in frequent) _logRow(l)]),
                  ],
                ],
              );
            },
          ),
          RowCard(
            children: [
              InfoRow(
                title: 'Browse all foods',
                subtitle: 'Categories, favourites and recipes',
                onTap: () => open<void>(context, FoodDatabaseScreen(meal: _meal, day: _day)),
              ),
              InfoRow(
                title: 'Create a custom food',
                subtitle: 'Copy the values from a packet label',
                onTap: () => open<void>(context, const CustomFoodScreen()),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}
