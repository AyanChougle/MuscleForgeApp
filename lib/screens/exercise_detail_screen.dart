// lib/screens/exercise_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/exercise.dart';
import '../theme/app_theme.dart';

class ExerciseDetailScreen extends StatelessWidget {
  final Exercise exercise;
  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(
        slivers: [
          // ─── App Bar ───
          SliverAppBar(
            backgroundColor: AppTheme.surface,
            expandedHeight: 200,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.accent.withValues(alpha: 0.2),
                      AppTheme.surface,
                    ],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Text(exercise.emoji,
                          style: const TextStyle(fontSize: 72)),
                      Text(
                        exercise.name.toUpperCase(),
                        style: GoogleFonts.barlow(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textPrimary,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ─── Content ───
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Tags Row
                Wrap(
                  spacing: 8,
                  children: [
                    _TagChip(exercise.muscleGroupLabel, AppTheme.accent),
                    _TagChip(exercise.difficultyLabel, _difficultyColor),
                    _TagChip(
                      exercise.equipment.contains(Equipment.none)
                          ? 'No Equipment'
                          : 'Equipment Needed',
                      AppTheme.success,
                    ),
                    _TagChip('${exercise.sets} sets × ${exercise.reps}',
                        Colors.blue),
                  ],
                ),
                const SizedBox(height: 24),

                // Why It Works
                _Section(
                  title: '🔬 WHY IT WORKS',
                  titleColor: AppTheme.success,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D1A0D),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppTheme.success.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      exercise.whyItWorks,
                      style: GoogleFonts.sourceCodePro(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Visual Demo Area (placeholder with instructions)
                _Section(
                  title: '📸 VISUAL GUIDE',
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.accent.withValues(alpha: 0.3),
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          height: 140,
                          decoration: BoxDecoration(
                            color: AppTheme.bg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(exercise.emoji,
                                    style: const TextStyle(fontSize: 60)),
                                const SizedBox(height: 8),
                                Text(
                                  '[ Video Demo Placeholder ]',
                                  style: GoogleFonts.sourceCodePro(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                Text(
                                  'Integrate with video_player package',
                                  style: GoogleFonts.sourceCodePro(
                                    fontSize: 10,
                                    color: AppTheme.textSecondary
                                        .withValues(alpha: 0.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Step-by-Step
                _Section(
                  title: '📋 STEP-BY-STEP',
                  child: Column(
                    children: List.generate(
                      exercise.steps.length,
                      (i) => _StepCard(
                        stepNumber: i + 1,
                        step: exercise.steps[i],
                        isLast: i == exercise.steps.length - 1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Common Mistakes
                _Section(
                  title: '⚠️ COMMON MISTAKES',
                  titleColor: Colors.orange,
                  child: Column(
                    children: exercise.commonMistakes
                        .map((m) => _MistakeItem(mistake: m))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 24),

                // Progression
                if (exercise.progression != null) ...[
                  _Section(
                    title: '⬆️ WHEN TO PROGRESS',
                    titleColor: AppTheme.accentLight,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppTheme.accent.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'When you can do the max reps easily, move to:',
                            style: GoogleFonts.barlow(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            exercise.progression!,
                            style: GoogleFonts.barlow(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Color get _difficultyColor {
    switch (exercise.difficulty) {
      case Difficulty.beginner:
        return AppTheme.success;
      case Difficulty.intermediate:
        return Colors.orange;
      case Difficulty.advanced:
        return Colors.red;
    }
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final Color color;
  const _TagChip(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.barlow(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  final Color? titleColor;
  const _Section({required this.title, required this.child, this.titleColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.barlow(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: titleColor ?? AppTheme.textPrimary,
            letterSpacing: 2.5,
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  final int stepNumber;
  final ExerciseStep step;
  final bool isLast;
  const _StepCard(
      {required this.stepNumber, required this.step, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.accent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '$stepNumber',
                  style: GoogleFonts.barlow(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: AppTheme.divider,
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.instruction,
                  style: GoogleFonts.sourceCodePro(
                    fontSize: 13,
                    color: AppTheme.textPrimary,
                    height: 1.5,
                  ),
                ),
                if (step.tip != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: Colors.amber.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('💡 ', style: TextStyle(fontSize: 12)),
                        Expanded(
                          child: Text(
                            step.tip!,
                            style: GoogleFonts.sourceCodePro(
                              fontSize: 11,
                              color: Colors.amber.shade300,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MistakeItem extends StatelessWidget {
  final String mistake;
  const _MistakeItem({required this.mistake});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          const Text('❌ ', style: TextStyle(fontSize: 14)),
          Expanded(
            child: Text(
              mistake,
              style: GoogleFonts.sourceCodePro(
                fontSize: 12,
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
