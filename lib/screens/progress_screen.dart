// lib/screens/progress_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../data/workout_data.dart';
import '../theme/app_theme.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.bg,
        title: const Text('YOUR PROGRESS'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Profile Card
          _ProfileCard(state: state),
          const SizedBox(height: 20),

          // 12-Week Roadmap
          const _Section(title: '12-WEEK ROADMAP'),
          const SizedBox(height: 12),
          _RoadmapCard(currentWeek: state.currentWeek),
          const SizedBox(height: 20),

          // Milestones
          const _Section(title: 'MILESTONES'),
          const SizedBox(height: 12),
          ...progressionMilestones.map((m) => _MilestoneCard(
                milestone: m,
                isReached: state.currentWeek > (m['week'] as int),
              )),
          const SizedBox(height: 20),

          // Adjust Weight
          const _Section(title: 'UPDATE PROFILE'),
          const SizedBox(height: 12),
          _WeightAdjuster(state: state),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.barlow(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: AppTheme.accent,
        letterSpacing: 3,
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final AppState state;
  const _ProfileCard({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.accent.withValues(alpha: 0.2),
            AppTheme.card,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppTheme.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Text('💪', style: TextStyle(fontSize: 32)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.userName,
                      style: GoogleFonts.barlow(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'Phase: ${state.currentPhase} (Week ${state.currentWeek}/12)',
                      style: GoogleFonts.sourceCodePro(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppTheme.divider),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatPill('🏋️', '${state.totalWorkoutsCompleted}', 'Sessions'),
              _StatPill('📅', '${state.workoutsThisWeek}/4', 'This Week'),
              _StatPill('⚖️', '${state.weightKg.toInt()}kg', 'Body Weight'),
              _StatPill(
                  '🥩', '${state.dailyProteinTarget.toInt()}g', 'Protein/day'),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String emoji, value, label;
  const _StatPill(this.emoji, this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        Text(
          value,
          style: GoogleFonts.barlow(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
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
    );
  }
}

class _RoadmapCard extends StatelessWidget {
  final int currentWeek;
  const _RoadmapCard({required this.currentWeek});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        children: [
          // Phase labels
          Row(
            children: [
              _PhaseBox(
                  'Foundation', '1–4', currentWeek <= 4, AppTheme.success),
              const SizedBox(width: 4),
              _PhaseBox('Build', '5–8', currentWeek > 4 && currentWeek <= 8,
                  Colors.blue),
              const SizedBox(width: 4),
              _PhaseBox('Intensify', '9–12', currentWeek > 8, AppTheme.accent),
            ],
          ),
          const SizedBox(height: 14),
          // Week grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 6,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: 1.2,
            ),
            itemCount: 12,
            itemBuilder: (context, i) {
              final week = i + 1;
              final isCurrent = week == currentWeek;
              final isPast = week < currentWeek;

              return Container(
                decoration: BoxDecoration(
                  color: isCurrent
                      ? AppTheme.accent
                      : isPast
                          ? AppTheme.success.withValues(alpha: 0.3)
                          : AppTheme.bg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isCurrent
                        ? AppTheme.accent
                        : isPast
                            ? AppTheme.success.withValues(alpha: 0.5)
                            : AppTheme.divider,
                  ),
                ),
                child: Center(
                  child: Text(
                    isPast ? '✓' : '$week',
                    style: GoogleFonts.barlow(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isCurrent
                          ? Colors.white
                          : isPast
                              ? AppTheme.success
                              : AppTheme.textSecondary,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PhaseBox extends StatelessWidget {
  final String label, weeks;
  final bool active;
  final Color color;
  const _PhaseBox(this.label, this.weeks, this.active, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.15) : AppTheme.bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? color.withValues(alpha: 0.5) : AppTheme.divider,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: GoogleFonts.barlow(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: active ? color : AppTheme.textSecondary,
              ),
            ),
            Text(
              'Wk $weeks',
              style: GoogleFonts.sourceCodePro(
                fontSize: 9,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  final Map<String, dynamic> milestone;
  final bool isReached;
  const _MilestoneCard({required this.milestone, required this.isReached});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isReached
            ? AppTheme.success.withValues(alpha: 0.08)
            : AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isReached
              ? AppTheme.success.withValues(alpha: 0.3)
              : AppTheme.divider,
        ),
      ),
      child: Row(
        children: [
          Text(
            isReached ? '🏆' : '⏳',
            style: const TextStyle(fontSize: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Week ${milestone['week']}: ',
                      style: GoogleFonts.barlow(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isReached
                            ? AppTheme.success
                            : AppTheme.textSecondary,
                      ),
                    ),
                    Text(
                      milestone['title'] as String,
                      style: GoogleFonts.barlow(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                Text(
                  milestone['description'] as String,
                  style: GoogleFonts.sourceCodePro(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '✓ ${milestone['milestone']}',
                  style: GoogleFonts.barlow(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isReached ? AppTheme.success : AppTheme.accent,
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

class _WeightAdjuster extends StatefulWidget {
  final AppState state;
  const _WeightAdjuster({required this.state});

  @override
  State<_WeightAdjuster> createState() => _WeightAdjusterState();
}

class _WeightAdjusterState extends State<_WeightAdjuster> {
  late double _weight;

  @override
  void initState() {
    super.initState();
    _weight = widget.state.weightKg;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Body Weight: ${_weight.toInt()} kg',
            style: GoogleFonts.barlow(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          Text(
            'Updates protein & calorie targets',
            style: GoogleFonts.sourceCodePro(
              fontSize: 11,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Slider(
            value: _weight,
            min: 45,
            max: 100,
            divisions: 55,
            activeColor: AppTheme.accent,
            inactiveColor: AppTheme.divider,
            onChanged: (v) => setState(() => _weight = v),
            onChangeEnd: (v) => widget.state.updateWeight(v),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('45 kg',
                  style: GoogleFonts.sourceCodePro(
                      fontSize: 10, color: AppTheme.textSecondary)),
              Text('100 kg',
                  style: GoogleFonts.sourceCodePro(
                      fontSize: 10, color: AppTheme.textSecondary)),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Daily targets → ${(_weight * 40 + 500).toInt()} kcal  |  ${(_weight * 2).toInt()}g protein',
              style: GoogleFonts.barlow(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
