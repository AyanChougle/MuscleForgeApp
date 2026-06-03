// lib/screens/workout_detail_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/workout.dart';
import '../models/app_state.dart';
import '../data/exercise_data.dart';
import '../theme/app_theme.dart';
import 'exercise_detail_screen.dart';

class WorkoutDetailScreen extends StatefulWidget {
  final WorkoutSession session;
  const WorkoutDetailScreen({super.key, required this.session});

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  bool _isWorkingOut = false;
  int _elapsedSeconds = 0;
  Timer? _timer;
  int _restCountdown = 0;
  Timer? _restTimer;

  final exercises = exerciseMap;

  void _startWorkout() {
    setState(() => _isWorkingOut = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsedSeconds++);
    });
  }

  void _startRestTimer(int seconds) {
    setState(() => _restCountdown = seconds);
    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_restCountdown <= 0) {
        t.cancel();
        setState(() => _restCountdown = 0);
      } else {
        setState(() => _restCountdown--);
      }
    });
  }

  void _finishWorkout() {
    _timer?.cancel();
    _restTimer?.cancel();
    final minutes = (_elapsedSeconds / 60).ceil();
    final state = context.read<AppState>();
    state.completeWorkout(widget.session.id, minutes);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '🎉 WORKOUT DONE!',
          style: GoogleFonts.barlow(
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Duration: $minutes minutes\n\nGreat work! Rest 24–48 hours before training the same muscles again.',
              style: GoogleFonts.sourceCodePro(
                color: AppTheme.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('BACK TO HOME'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _restTimer?.cancel();
    super.dispose();
  }

  String get _formatTime {
    final m = _elapsedSeconds ~/ 60;
    final s = _elapsedSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final sessionExercises = widget.session.exerciseIds
        .map((id) => exercises[id])
        .where((e) => e != null)
        .cast<dynamic>()
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            backgroundColor: AppTheme.surface,
            pinned: true,
            expandedHeight: 160,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1A0A05), AppTheme.surface],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 70, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      widget.session.name.toUpperCase(),
                      style: GoogleFonts.barlow(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      widget.session.focus,
                      style: GoogleFonts.sourceCodePro(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Timer + Start button
                _TimerCard(
                  isWorkingOut: _isWorkingOut,
                  timeDisplay: _formatTime,
                  restCountdown: _restCountdown,
                  onStart: _startWorkout,
                  onFinish: _finishWorkout,
                ),
                const SizedBox(height: 24),

                // Session info
                Row(
                  children: [
                    _InfoBadge('⏱️ ~${widget.session.estimatedMinutes}min'),
                    const SizedBox(width: 10),
                    _InfoBadge('📋 ${sessionExercises.length} exercises'),
                    const SizedBox(width: 10),
                    _InfoBadge('Week ${widget.session.week}'),
                  ],
                ),
                const SizedBox(height: 24),

                Text(
                  'EXERCISES IN ORDER',
                  style: GoogleFonts.barlow(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accent,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 12),

                ...sessionExercises.asMap().entries.map((entry) {
                  final i = entry.key;
                  final ex = entry.value;
                  return _SessionExerciseCard(
                    exercise: ex,
                    orderIndex: i + 1,
                    onRestTap: () => _startRestTimer(ex.restSeconds),
                  );
                }),

                const SizedBox(height: 12),

                // Science note
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D1A0D),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppTheme.success.withValues(alpha: 0.2)),
                  ),
                  child: Text(
                    '🔬 Muscle grows during REST, not during the workout. '
                    'Rest adequately between sets (60–90 sec) and sleep 7–9 hours tonight.',
                    style: GoogleFonts.sourceCodePro(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimerCard extends StatelessWidget {
  final bool isWorkingOut;
  final String timeDisplay;
  final int restCountdown;
  final VoidCallback onStart, onFinish;

  const _TimerCard({
    required this.isWorkingOut,
    required this.timeDisplay,
    required this.restCountdown,
    required this.onStart,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.accent.withValues(alpha: 0.15),
            AppTheme.card,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          if (isWorkingOut) ...[
            Text(
              timeDisplay,
              style: GoogleFonts.barlow(
                fontSize: 56,
                fontWeight: FontWeight.w900,
                color: AppTheme.textPrimary,
                height: 1,
              ),
            ),
            if (restCountdown > 0) ...[
              const SizedBox(height: 8),
              Text(
                'REST: ${restCountdown}s remaining',
                style: GoogleFonts.barlow(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.accentLight,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onFinish,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.success,
                ),
                child: const Text('FINISH WORKOUT ✅'),
              ),
            ),
          ] else ...[
            Text(
              'READY?',
              style: GoogleFonts.barlow(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: AppTheme.textPrimary,
              ),
            ),
            Text(
              'Review exercises below, then start.',
              style: GoogleFonts.sourceCodePro(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onStart,
                child: const Text('START WORKOUT 🔥'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final String label;
  const _InfoBadge(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Text(
        label,
        style: GoogleFonts.barlow(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }
}

class _SessionExerciseCard extends StatefulWidget {
  final dynamic exercise;
  final int orderIndex;
  final VoidCallback onRestTap;

  const _SessionExerciseCard({
    required this.exercise,
    required this.orderIndex,
    required this.onRestTap,
  });

  @override
  State<_SessionExerciseCard> createState() => _SessionExerciseCardState();
}

class _SessionExerciseCardState extends State<_SessionExerciseCard> {
  int _completedSets = 0;

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    final totalSets = ex.sets as int? ?? 3;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _completedSets >= totalSets
            ? AppTheme.success.withValues(alpha: 0.08)
            : AppTheme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _completedSets >= totalSets
              ? AppTheme.success.withValues(alpha: 0.3)
              : AppTheme.divider,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Order number
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    '${widget.orderIndex}',
                    style: GoogleFonts.barlow(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ex.name,
                      style: GoogleFonts.barlow(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      '$totalSets sets × ${ex.reps}',
                      style: GoogleFonts.sourceCodePro(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExerciseDetailScreen(exercise: ex),
                  ),
                ),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.bg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.divider),
                  ),
                  child: Text(
                    'HOW-TO',
                    style: GoogleFonts.barlow(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Set trackers
          Row(
            children: [
              ...List.generate(totalSets, (i) {
                final done = i < _completedSets;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (done) {
                          _completedSets = i;
                        } else {
                          _completedSets = i + 1;
                          if (i + 1 < totalSets) widget.onRestTap();
                        }
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 36,
                      decoration: BoxDecoration(
                        color: done ? AppTheme.success : AppTheme.bg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: done ? AppTheme.success : AppTheme.divider,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          done ? '✓' : '${i + 1}',
                          style: GoogleFonts.barlow(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: done ? Colors.white : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const Spacer(),
              if (_completedSets < totalSets)
                GestureDetector(
                  onTap: widget.onRestTap,
                  child: Text(
                    'Rest ${ex.restSeconds}s ⏱️',
                    style: GoogleFonts.barlow(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.accentLight,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
