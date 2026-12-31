// lib/data/workout_data.dart
import '../models/workout.dart';

const programLength = 12;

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
          'pushup_diamond',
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
          'pushup_diamond',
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
          'pushup_diamond'
        ],
        estimatedMinutes: 30,
      ),
    ],
  ),
  const WeeklyProgram(
    weekNumber: 4,
    phase: 'Foundation — Deload',
    phaseDescription:
        'Deload week: two sets per exercise instead of three. This is NOT optional laziness — it\'s when your '
        'nervous system recovers and consolidates strength gains. You\'ll come back stronger.',
    sessions: [
      WorkoutSession(
        id: 'w4_d1',
        name: 'Light Push (Deload)',
        focus: 'Active Recovery',
        week: 4,
        day: 1,
        sets: 2,
        exerciseIds: ['pushup_standard', 'pike_pushup', 'plank'],
        estimatedMinutes: 20,
      ),
      WorkoutSession(
        id: 'w4_d2',
        name: 'Light Pull & Legs (Deload)',
        focus: 'Active Recovery',
        week: 4,
        day: 2,
        sets: 2,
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
          'pushup_diamond',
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
        exerciseIds: ['pike_pushup', 'pushup_diamond', 'inverted_row', 'plank'],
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

  const WeeklyProgram(
    weekNumber: 6,
    phase: 'Build',
    phaseDescription: 'Same movements in new orders. Aim for one more rep per set than last week, with clean form.',
    sessions: [
      WorkoutSession(
        id: 'w6_d1',
        name: 'Push Strength',
        focus: 'Chest, Shoulders & Triceps',
        week: 6,
        day: 1,
        sets: 3,
        exerciseIds: ['pushup_diamond', 'pushup_decline', 'pike_pushup', 'pushup_standard', 'plank'],
        estimatedMinutes: 31,
      ),
      WorkoutSession(
        id: 'w6_d2',
        name: 'Pull & Core',
        focus: 'Back & Core',
        week: 6,
        day: 2,
        sets: 4,
        exerciseIds: ['inverted_row', 'superman', 'dead_bug', 'plank'],
        estimatedMinutes: 28,
      ),
      WorkoutSession(
        id: 'w6_d3',
        name: 'Leg Day',
        focus: 'Legs & Glutes',
        week: 6,
        day: 3,
        sets: 3,
        exerciseIds: ['bulgarian_split', 'squat_bodyweight', 'mountain_climber', 'dead_bug'],
        estimatedMinutes: 23,
      ),
      WorkoutSession(
        id: 'w6_d4',
        name: 'Full Body Conditioning',
        focus: 'Conditioning',
        week: 6,
        day: 4,
        sets: 3,
        exerciseIds: ['burpee', 'pushup_decline', 'inverted_row', 'squat_bodyweight', 'mountain_climber'],
        estimatedMinutes: 31,
      ),
    ],
  ),
  const WeeklyProgram(
    weekNumber: 7,
    phase: 'Build',
    phaseDescription: 'The biggest week of this phase: four sets on the main days. Sleep well and eat to your target.',
    sessions: [
      WorkoutSession(
        id: 'w7_d1',
        name: 'Push Volume',
        focus: 'Chest, Shoulders & Triceps',
        week: 7,
        day: 1,
        sets: 4,
        exerciseIds: ['pushup_decline', 'pushup_diamond', 'pike_pushup', 'plank'],
        estimatedMinutes: 33,
      ),
      WorkoutSession(
        id: 'w7_d2',
        name: 'Pull & Legs Volume',
        focus: 'Back & Legs',
        week: 7,
        day: 2,
        sets: 4,
        exerciseIds: ['inverted_row', 'bulgarian_split', 'superman', 'dead_bug'],
        estimatedMinutes: 31,
      ),
      WorkoutSession(
        id: 'w7_d3',
        name: 'Shoulders & Arms',
        focus: 'Shoulders & Triceps',
        week: 7,
        day: 3,
        sets: 3,
        exerciseIds: ['pike_pushup', 'pushup_diamond', 'inverted_row', 'plank'],
        estimatedMinutes: 25,
      ),
      WorkoutSession(
        id: 'w7_d4',
        name: 'Leg Conditioning',
        focus: 'Legs & Conditioning',
        week: 7,
        day: 4,
        sets: 3,
        exerciseIds: ['squat_bodyweight', 'bulgarian_split', 'burpee', 'mountain_climber'],
        estimatedMinutes: 25,
      ),
    ],
  ),
  const WeeklyProgram(
    weekNumber: 8,
    phase: 'Build, lighter week',
    phaseDescription: 'Two sets per exercise. Recover, then test yourself against the week 8 milestone.',
    sessions: [
      WorkoutSession(
        id: 'w8_d1',
        name: 'Light Push',
        focus: 'Recovery',
        week: 8,
        day: 1,
        sets: 2,
        exerciseIds: ['pushup_standard', 'pike_pushup', 'plank'],
        estimatedMinutes: 13,
      ),
      WorkoutSession(
        id: 'w8_d2',
        name: 'Light Pull & Legs',
        focus: 'Recovery',
        week: 8,
        day: 2,
        sets: 2,
        exerciseIds: ['inverted_row', 'bulgarian_split', 'dead_bug'],
        estimatedMinutes: 13,
      ),
      WorkoutSession(
        id: 'w8_d3',
        name: 'Milestone Check',
        focus: 'Decline Push-Ups, Split Squats & Plank',
        week: 8,
        day: 3,
        sets: 2,
        exerciseIds: ['pushup_decline', 'bulgarian_split', 'plank'],
        estimatedMinutes: 13,
      ),
    ],
  ),
  const WeeklyProgram(
    weekNumber: 9,
    phase: 'Intensify',
    phaseDescription: 'Slow every lowering phase to 3 seconds. Stop each set with 1 or 2 good reps left.',
    sessions: [
      WorkoutSession(
        id: 'w9_d1',
        name: 'Slow Push',
        focus: 'Chest & Triceps',
        week: 9,
        day: 1,
        sets: 3,
        exerciseIds: ['pushup_diamond', 'pushup_decline', 'pushup_standard', 'plank'],
        estimatedMinutes: 24,
      ),
      WorkoutSession(
        id: 'w9_d2',
        name: 'Slow Pull & Core',
        focus: 'Back & Core',
        week: 9,
        day: 2,
        sets: 4,
        exerciseIds: ['inverted_row', 'superman', 'dead_bug', 'plank'],
        estimatedMinutes: 28,
      ),
      WorkoutSession(
        id: 'w9_d3',
        name: 'Single-Leg Strength',
        focus: 'Legs & Glutes',
        week: 9,
        day: 3,
        sets: 4,
        exerciseIds: ['bulgarian_split', 'squat_bodyweight', 'dead_bug'],
        estimatedMinutes: 23,
      ),
      WorkoutSession(
        id: 'w9_d4',
        name: 'Shoulders & Engine',
        focus: 'Shoulders & Conditioning',
        week: 9,
        day: 4,
        sets: 3,
        exerciseIds: ['pike_pushup', 'burpee', 'mountain_climber'],
        estimatedMinutes: 20,
      ),
    ],
  ),
  const WeeklyProgram(
    weekNumber: 10,
    phase: 'Intensify',
    phaseDescription: 'Four sets of the hardest push and leg work. Keep the full rest between sets.',
    sessions: [
      WorkoutSession(
        id: 'w10_d1',
        name: 'Heavy Push',
        focus: 'Chest, Shoulders & Triceps',
        week: 10,
        day: 1,
        sets: 4,
        exerciseIds: ['pushup_diamond', 'pike_pushup', 'pushup_decline', 'plank'],
        estimatedMinutes: 33,
      ),
      WorkoutSession(
        id: 'w10_d2',
        name: 'Heavy Pull',
        focus: 'Back & Core',
        week: 10,
        day: 2,
        sets: 4,
        exerciseIds: ['inverted_row', 'superman', 'dead_bug'],
        estimatedMinutes: 21,
      ),
      WorkoutSession(
        id: 'w10_d3',
        name: 'Heavy Legs',
        focus: 'Legs & Glutes',
        week: 10,
        day: 3,
        sets: 4,
        exerciseIds: ['bulgarian_split', 'squat_bodyweight', 'mountain_climber'],
        estimatedMinutes: 23,
      ),
      WorkoutSession(
        id: 'w10_d4',
        name: 'Full Body Circuit',
        focus: 'Conditioning',
        week: 10,
        day: 4,
        sets: 3,
        exerciseIds: ['burpee', 'pushup_standard', 'inverted_row', 'squat_bodyweight', 'mountain_climber'],
        estimatedMinutes: 30,
      ),
    ],
  ),
  const WeeklyProgram(
    weekNumber: 11,
    phase: 'Intensify',
    phaseDescription: 'Peak week. Match last week, then add reps where you can.',
    sessions: [
      WorkoutSession(
        id: 'w11_d1',
        name: 'Peak Push',
        focus: 'Chest, Shoulders & Triceps',
        week: 11,
        day: 1,
        sets: 4,
        exerciseIds: ['pushup_diamond', 'pushup_decline', 'pike_pushup', 'pushup_standard', 'plank'],
        estimatedMinutes: 40,
      ),
      WorkoutSession(
        id: 'w11_d2',
        name: 'Peak Pull & Legs',
        focus: 'Back & Legs',
        week: 11,
        day: 2,
        sets: 4,
        exerciseIds: ['inverted_row', 'bulgarian_split', 'superman', 'squat_bodyweight'],
        estimatedMinutes: 32,
      ),
      WorkoutSession(
        id: 'w11_d3',
        name: 'Arms & Core',
        focus: 'Triceps, Back & Core',
        week: 11,
        day: 3,
        sets: 3,
        exerciseIds: ['pushup_diamond', 'inverted_row', 'dead_bug', 'plank'],
        estimatedMinutes: 23,
      ),
      WorkoutSession(
        id: 'w11_d4',
        name: 'Peak Conditioning',
        focus: 'Conditioning',
        week: 11,
        day: 4,
        sets: 3,
        exerciseIds: ['burpee', 'mountain_climber', 'squat_bodyweight', 'pushup_decline'],
        estimatedMinutes: 24,
      ),
    ],
  ),
  const WeeklyProgram(
    weekNumber: 12,
    phase: 'Intensify, final week',
    phaseDescription: 'Two lighter days, then your final test. Compare it with week 1.',
    sessions: [
      WorkoutSession(
        id: 'w12_d1',
        name: 'Light Push',
        focus: 'Recovery',
        week: 12,
        day: 1,
        sets: 2,
        exerciseIds: ['pushup_standard', 'pike_pushup', 'dead_bug'],
        estimatedMinutes: 13,
      ),
      WorkoutSession(
        id: 'w12_d2',
        name: 'Light Pull & Legs',
        focus: 'Recovery',
        week: 12,
        day: 2,
        sets: 2,
        exerciseIds: ['inverted_row', 'squat_bodyweight', 'plank'],
        estimatedMinutes: 12,
      ),
      WorkoutSession(
        id: 'w12_d3',
        name: 'Final Test',
        focus: 'Full Body',
        week: 12,
        day: 3,
        sets: 2,
        exerciseIds: ['pushup_diamond', 'inverted_row', 'bulgarian_split', 'plank'],
        estimatedMinutes: 18,
      ),
    ],
  ),
];

String phaseOf(int week) => week <= 4 ? 'Foundation' : (week <= 8 ? 'Build' : 'Intensify');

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
        'Significant physique transformation. Keep training to hold on to it.',
    'milestone': 'Diamond push-ups / Pistol squat negatives / 90-sec plank',
  },
];
