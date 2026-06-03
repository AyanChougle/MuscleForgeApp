// lib/screens/exercise_library_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/exercise_data.dart';
import '../models/exercise.dart';
import '../theme/app_theme.dart';
import 'exercise_detail_screen.dart';

class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  MuscleGroup? _selectedGroup;
  Difficulty? _selectedDifficulty;

  List<Exercise> get filtered {
    return exerciseLibrary.where((e) {
      if (_selectedGroup != null && e.muscleGroup != _selectedGroup) {
        return false;
      }
      if (_selectedDifficulty != null && e.difficulty != _selectedDifficulty) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.bg,
        title: const Text('EXERCISE LIBRARY'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter chips
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                // Muscle group filters
                ...MuscleGroup.values.map((g) {
                  final selected = _selectedGroup == g;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(
                        _groupLabel(g),
                        style: GoogleFonts.barlow(
                          fontWeight: FontWeight.w600,
                          color:
                              selected ? Colors.white : AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      selected: selected,
                      onSelected: (_) => setState(() {
                        _selectedGroup = selected ? null : g;
                      }),
                      backgroundColor: AppTheme.card,
                      selectedColor: AppTheme.accent,
                      checkmarkColor: Colors.white,
                      side: BorderSide(
                        color: selected ? AppTheme.accent : AppTheme.divider,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          // Exercise list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                return _ExerciseCard(exercise: filtered[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  String _groupLabel(MuscleGroup g) {
    switch (g) {
      case MuscleGroup.chest:
        return '💪 Chest';
      case MuscleGroup.back:
        return '🔙 Back';
      case MuscleGroup.shoulders:
        return '🦾 Shoulders';
      case MuscleGroup.arms:
        return '💎 Arms';
      case MuscleGroup.core:
        return '📏 Core';
      case MuscleGroup.legs:
        return '🦵 Legs';
      case MuscleGroup.fullBody:
        return '🌪️ Full Body';
    }
  }
}

class _ExerciseCard extends StatelessWidget {
  final Exercise exercise;
  const _ExerciseCard({required this.exercise});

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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ExerciseDetailScreen(exercise: exercise),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Row(
          children: [
            // Emoji icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Center(
                child:
                    Text(exercise.emoji, style: const TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: GoogleFonts.barlow(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _Chip(
                          exercise.muscleGroupLabel,
                          AppTheme.accent.withValues(alpha: 0.2),
                          AppTheme.accent),
                      const SizedBox(width: 6),
                      _Chip(
                          exercise.difficultyLabel,
                          _difficultyColor.withValues(alpha: 0.15),
                          _difficultyColor),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${exercise.sets} sets × ${exercise.reps}  •  ${exercise.restSeconds}s rest',
                    style: GoogleFonts.sourceCodePro(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            // Equipment tags
            Column(
              children:
                  exercise.equipment.map((e) => _equipmentIcon(e)).toList(),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right,
                color: AppTheme.textSecondary, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _equipmentIcon(Equipment e) {
    switch (e) {
      case Equipment.none:
        return const Text('🏠', style: TextStyle(fontSize: 14));
      case Equipment.resistanceBand:
        return const Text('🎗️', style: TextStyle(fontSize: 14));
      case Equipment.dumbbells:
        return const Text('🏋️', style: TextStyle(fontSize: 14));
      case Equipment.chair:
        return const Text('🪑', style: TextStyle(fontSize: 14));
    }
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color bg, fg;
  const _Chip(this.label, this.bg, this.fg);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.barlow(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: fg,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
