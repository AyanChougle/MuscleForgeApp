// lib/data/workout_data.dart
import '../models/workout.dart';

final List<WeeklyProgram> twelveWeekProgram = [
  // ─── WEEKS 1–4: FOUNDATION ───
  const WeeklyProgram(
    weekNumber: 1,
    phase: 'Foundation',
    phaseDescription:
        'Build movement patterns, correct form, and prepare joints/tendons for heavier work. '
        'Focus on controlling every rep. If this feels easy, that\'s intentional — '
        'your tendons need time to adapt before your muscles.',
    sessions: [
      WorkoutSession(
        id: 'w1_d1',
        name: 'Push Day A',
        focus: 'Chest & Triceps',
        week: 1,
        day: 1,
        exerciseIds: [
          'pushup_standard',
          'diamond_pushup',
          'pike_pushup',
          'plank'
        ],
        estimatedMinutes: 30,
      ),
      WorkoutSession(
        id: 'w1_d2',
        name: 'Pull & Legs A',
        focus: 'Back, Biceps & Legs',
        week: 1,
        day: 2,
        exerciseIds: [
          'inverted_row',
          'superman',
          'squat_bodyweight',
          'dead_bug'
        ],
        estimatedMinutes: 35,
      ),
      WorkoutSession(
        id: 'w1_d3',
        name: 'Full Body Circuit',
        focus: 'Endurance & Conditioning',
        week: 1,
        day: 3,
        exerciseIds: [
          'burpee',
          'mountain_climber',
          'squat_bodyweight',
          'plank'
        ],
        estimatedMinutes: 25,
      ),
    ],
  ),
  const WeeklyProgram(
    weekNumber: 2,
    phase: 'Foundation',
    phaseDescription:
        'Add one set to each exercise. Begin tracking your rep counts to ensure progressive overload.',
    sessions: [
      WorkoutSession(
        id: 'w2_d1',
        name: 'Push Day A+',
        focus: 'Chest & Triceps',
        week: 2,
        day: 1,
        exerciseIds: [
          'pushup_standard',
          'pushup_decline',
          'diamond_pushup',
          'pike_pushup',
          'plank'
        ],
        estimatedMinutes: 38,
      ),
      WorkoutSession(
        id: 'w2_d2',
        name: 'Pull & Legs A+',
        focus: 'Back, Biceps & Legs',
        week: 2,
        day: 2,
        exerciseIds: [
          'inverted_row',
          'superman',
          'squat_bodyweight',
          'bulgarian_split',
          'dead_bug'
        ],
        estimatedMinutes: 42,
      ),
      WorkoutSession(
        id: 'w2_d3',
        name: 'Full Body Circuit+',
        focus: 'Conditioning',
        week: 2,
        day: 3,
        exerciseIds: ['burpee', 'mountain_climber', 'bulgarian_split', 'plank'],
        estimatedMinutes: 30,
      ),
    ],
  ),
  const WeeklyProgram(
    weekNumber: 3,
    phase: 'Foundation',
    phaseDescription:
        'Focus on tempo: 3 seconds down, 1 second pause, 1 second up. Slower = harder = more growth.',
    sessions: [
      WorkoutSession(
        id: 'w3_d1',
        name: 'Push Day B (Tempo)',
        focus: 'Chest & Shoulders',
        week: 3,
        day: 1,
        exerciseIds: [
          'pushup_standard',
          'pushup_decline',
          'pike_pushup',
          'plank'
        ],
        estimatedMinutes: 40,
      ),
      WorkoutSession(
        id: 'w3_d2',
        name: 'Pull & Legs B (Tempo)',
        focus: 'Back & Legs',
        week: 3,
        day: 2,
        exerciseIds: [
          'inverted_row',
          'superman',
          'bulgarian_split',
          'dead_bug'
        ],
        estimatedMinutes: 40,
      ),
      WorkoutSession(
        id: 'w3_d3',
        name: 'Power Circuit',
        focus: 'Explosive Strength',
        week: 3,
        day: 3,
        exerciseIds: [
          'burpee',
          'squat_bodyweight',
          'mountain_climber',
          'diamond_pushup'
        ],
        estimatedMinutes: 30,
      ),
    ],
  ),
  const WeeklyProgram(
    weekNumber: 4,
    phase: 'Foundation — Deload',
    phaseDescription:
        'Deload week: reduce sets by 40%. This is NOT optional laziness — it\'s when your '
        'nervous system recovers and consolidates strength gains. You\'ll come back stronger.',
    sessions: [
      WorkoutSession(
        id: 'w4_d1',
        name: 'Light Push (Deload)',
        focus: 'Active Recovery',
        week: 4,
        day: 1,
        exerciseIds: ['pushup_standard', 'pike_pushup', 'plank'],
        estimatedMinutes: 20,
      ),
      WorkoutSession(
        id: 'w4_d2',
        name: 'Light Pull & Legs (Deload)',
        focus: 'Active Recovery',
        week: 4,
        day: 2,
        exerciseIds: ['inverted_row', 'squat_bodyweight', 'dead_bug'],
        estimatedMinutes: 20,
      ),
    ],
  ),

  // ─── WEEKS 5–8: BUILD ───
  const WeeklyProgram(
    weekNumber: 5,
    phase: 'Build',
    phaseDescription:
        'Volume increases significantly. Add harder variations of exercises. '
        'If you can do 15+ reps easily, it\'s time to progress.',
    sessions: [
      WorkoutSession(
        id: 'w5_d1',
        name: 'Push Day C',
        focus: 'Upper Body Push',
        week: 5,
        day: 1,
        exerciseIds: [
          'pushup_decline',
          'diamond_pushup',
          'pike_pushup',
          'plank'
        ],
        estimatedMinutes: 45,
      ),
      WorkoutSession(
        id: 'w5_d2',
        name: 'Pull & Legs C',
        focus: 'Pull & Lower Body',
        week: 5,
        day: 2,
        exerciseIds: [
          'inverted_row',
          'superman',
          'bulgarian_split',
          'dead_bug'
        ],
        estimatedMinutes: 45,
      ),
      WorkoutSession(
        id: 'w5_d3',
        name: 'Upper Body Focus',
        focus: 'Shoulders & Arms',
        week: 5,
        day: 3,
        exerciseIds: ['pike_pushup', 'diamond_pushup', 'inverted_row', 'plank'],
        estimatedMinutes: 40,
      ),
      WorkoutSession(
        id: 'w5_d4',
        name: 'Lower Body Power',
        focus: 'Legs & Conditioning',
        week: 5,
        day: 4,
        exerciseIds: [
          'bulgarian_split',
          'squat_bodyweight',
          'burpee',
          'mountain_climber'
        ],
        estimatedMinutes: 38,
      ),
    ],
  ),
];

// Progression milestones
final List<Map<String, dynamic>> progressionMilestones = [
  {
    'week': 4,
    'title': 'Foundation Complete',
    'description':
        'You\'ve built movement quality. Joints and tendons are ready for more volume.',
    'milestone': '20 standard push-ups / 15 inverted rows / 30-sec plank',
  },
  {
    'week': 8,
    'title': 'Build Phase Done',
    'description':
        'Noticeable muscle fullness. Others will start noticing changes.',
    'milestone': 'Decline push-ups / Bulgarian split squats / 1-min plank',
  },
  {
    'week': 12,
    'title': 'Intensify Complete',
    'description':
        'Significant physique transformation. You\'re in the top 20% of home trainers.',
    'milestone': 'Diamond push-ups / Pistol squat negatives / 90-sec plank',
  },
];
