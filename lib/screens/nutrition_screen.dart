// lib/screens/nutrition_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../data/nutrition_data.dart';
import '../models/meal.dart';
import '../models/app_state.dart';
import '../theme/app_theme.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.bg,
        title: const Text('NUTRITION HQ'),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppTheme.accent,
          labelColor: AppTheme.accent,
          unselectedLabelColor: AppTheme.textSecondary,
          labelStyle:
              GoogleFonts.barlow(fontWeight: FontWeight.w700, fontSize: 12),
          tabs: const [
            Tab(text: 'MEAL PLAN'),
            Tab(text: 'MEAL LIBRARY'),
            Tab(text: 'SCIENCE'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _MealPlanTab(state: state),
          _MealLibraryTab(),
          _ScienceTab(),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
class _MealPlanTab extends StatefulWidget {
  final AppState state;
  const _MealPlanTab({required this.state});

  @override
  State<_MealPlanTab> createState() => _MealPlanTabState();
}

class _MealPlanTabState extends State<_MealPlanTab> {
  int _selectedDayIndex = 0;

  @override
  Widget build(BuildContext context) {
    final dayPlan = weeklyMealPlan[_selectedDayIndex];

    return Column(
      children: [
        // Daily targets
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR DAILY TARGETS',
                style: GoogleFonts.barlow(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.accent,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _TargetStat(
                    label: 'Calories',
                    value: '${widget.state.dailyCalorieTarget.toInt()}',
                    unit: 'kcal',
                    color: AppTheme.accent,
                  ),
                  _TargetStat(
                    label: 'Protein',
                    value: '${widget.state.dailyProteinTarget.toInt()}',
                    unit: 'g',
                    color: Colors.blue,
                  ),
                  _TargetStat(
                    label: 'Body Weight',
                    value: '${widget.state.weightKg.toInt()}',
                    unit: 'kg',
                    color: AppTheme.success,
                  ),
                ],
              ),
            ],
          ),
        ),

        // Day selector
        SizedBox(
          height: 48,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: weeklyMealPlan.length,
            itemBuilder: (context, i) {
              final selected = i == _selectedDayIndex;
              return GestureDetector(
                onTap: () => setState(() => _selectedDayIndex = i),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.accent : AppTheme.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected ? AppTheme.accent : AppTheme.divider,
                    ),
                  ),
                  child: Text(
                    weeklyMealPlan[i].day.substring(0, 3).toUpperCase(),
                    style: GoogleFonts.barlow(
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Macros summary
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              _MacroBadge(
                '${dayPlan.totalCalories} kcal',
                Icons.local_fire_department,
                AppTheme.accent,
              ),
              const SizedBox(width: 8),
              _MacroBadge(
                '${dayPlan.totalProtein.toInt()}g protein',
                Icons.fitness_center,
                Colors.blue,
              ),
              const SizedBox(width: 8),
              _MacroBadge(
                '≈\$${dayPlan.totalCost.toStringAsFixed(2)}',
                Icons.attach_money,
                AppTheme.success,
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Meals list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: dayPlan.meals.length,
            itemBuilder: (context, i) => _MealCard(meal: dayPlan.meals[i]),
          ),
        ),
      ],
    );
  }
}

class _TargetStat extends StatelessWidget {
  final String label, value, unit;
  final Color color;
  const _TargetStat(
      {required this.label,
      required this.value,
      required this.unit,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: GoogleFonts.barlow(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
                TextSpan(
                  text: unit,
                  style: GoogleFonts.barlow(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Text(
            label,
            style: GoogleFonts.sourceCodePro(
              fontSize: 10,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _MacroBadge(this.label, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.barlow(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MealCard extends StatefulWidget {
  final Meal meal;
  const _MealCard({required this.meal});

  @override
  State<_MealCard> createState() => _MealCardState();
}

class _MealCardState extends State<_MealCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final m = widget.meal;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Text(m.emoji, style: const TextStyle(fontSize: 32)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.name,
                          style: GoogleFonts.barlow(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          '${m.calories} kcal  •  ${m.proteinG.toInt()}g protein  •  ⏱️ ${m.prepMinutes}min',
                          style: GoogleFonts.sourceCodePro(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '\$${m.estimatedCost.toStringAsFixed(2)}',
                        style: GoogleFonts.barlow(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.success,
                        ),
                      ),
                      Text(
                        m.mealType.toUpperCase(),
                        style: GoogleFonts.barlow(
                          fontSize: 10,
                          color: AppTheme.textSecondary,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppTheme.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(color: AppTheme.divider, height: 1),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ingredients
                  Text(
                    'INGREDIENTS',
                    style: GoogleFonts.barlow(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.accent,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...m.ingredients.map((ing) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '• ${ing.name}',
                              style: GoogleFonts.sourceCodePro(
                                fontSize: 12,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            Text(
                              ing.amount,
                              style: GoogleFonts.sourceCodePro(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 14),

                  // Instructions
                  Text(
                    'INSTRUCTIONS',
                    style: GoogleFonts.barlow(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.accent,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...m.instructions.asMap().entries.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${e.key + 1}. ',
                              style: GoogleFonts.barlow(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.accent,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                e.value,
                                style: GoogleFonts.sourceCodePro(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 12),

                  // Why It Helps
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D1A0D),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: AppTheme.success.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      '🔬 ${m.whyItHelps}',
                      style: GoogleFonts.sourceCodePro(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
class _MealLibraryTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final types = ['breakfast', 'lunch', 'dinner', 'snack'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: types.map((type) {
        final meals = mealLibrary.where((m) => m.mealType == type).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                type.toUpperCase(),
                style: GoogleFonts.barlow(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.accent,
                  letterSpacing: 3,
                ),
              ),
            ),
            ...meals.map((m) => _MealCard(meal: m)),
          ],
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────
class _ScienceTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'THE SCIENCE OF MUSCLE GAIN',
          style: GoogleFonts.barlow(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Understanding WHY you eat what you eat makes you consistent.',
          style: GoogleFonts.sourceCodePro(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        ...nutritionPrinciples.map((p) => _PrincipleCard(principle: p)),
      ],
    );
  }
}

class _PrincipleCard extends StatelessWidget {
  final Map<String, String> principle;
  const _PrincipleCard({required this.principle});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(principle['emoji']!, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Text(
                principle['title']!,
                style: GoogleFonts.barlow(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            principle['description']!,
            style: GoogleFonts.sourceCodePro(
              fontSize: 13,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.accent.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Text('💡 ', style: TextStyle(fontSize: 14)),
                Expanded(
                  child: Text(
                    principle['tip']!,
                    style: GoogleFonts.barlow(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.accentLight,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
