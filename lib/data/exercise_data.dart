// lib/data/exercise_data.dart
import '../models/exercise.dart';

final List<Exercise> exerciseLibrary = [
  // ─────────────────────────────────────────
  // CHEST
  // ─────────────────────────────────────────
  const Exercise(
    id: 'pushup_standard',
    name: 'Standard Push-Up',
    emoji: '💪',
    muscleGroup: MuscleGroup.chest,
    difficulty: Difficulty.beginner,
    equipment: [Equipment.none],
    whyItWorks:
        'Activates pectoralis major, anterior deltoids, and triceps simultaneously. '
        'The bodyweight load creates sufficient mechanical tension to stimulate hypertrophy '
        'when done with progressive overload (more reps, slower tempo, or harder variations).',
    steps: [
      ExerciseStep(
        instruction:
            'Start in a high plank: hands slightly wider than shoulder-width, '
            'fingers pointing forward, body forming a straight line from head to heels.',
        tip:
            'Squeeze your glutes and brace your core like you\'re about to be punched.',
      ),
      ExerciseStep(
        instruction:
            'Lower your chest toward the floor by bending your elbows at ~45° to your torso. '
            'Keep elbows from flaring out to 90°.',
        tip:
            'Think: "bend the floor apart" with your hands to engage chest more.',
      ),
      ExerciseStep(
        instruction: 'Push the floor away until arms are fully extended. '
            'Squeeze your chest at the top.',
        tip:
            'At the top, push slightly forward (protract scapula) for full chest activation.',
      ),
    ],
    commonMistakes: [
      'Hips sagging — keep core tight throughout',
      'Flaring elbows too wide — causes shoulder impingement',
      'Partial reps — chest should nearly touch the floor',
      'Head dropping — keep neutral spine, eyes slightly forward',
    ],
    progression:
        'Diamond Push-Up → Archer Push-Up → Pike Push-Up → Decline Push-Up',
    sets: 3,
    reps: '8–15',
    restSeconds: 60,
  ),

  const Exercise(
    id: 'pushup_decline',
    name: 'Decline Push-Up',
    emoji: '🔼',
    muscleGroup: MuscleGroup.chest,
    difficulty: Difficulty.intermediate,
    equipment: [Equipment.chair],
    whyItWorks:
        'Elevating your feet shifts emphasis to the upper chest (clavicular head), '
        'creating a more complete chest development. Upper chest is often underdeveloped '
        'in beginners and gives the "filled out" look.',
    steps: [
      ExerciseStep(
        instruction:
            'Place your feet on a chair or elevated surface (30–45 cm high). '
            'Hands on the floor, slightly wider than shoulder-width.',
      ),
      ExerciseStep(
        instruction:
            'Keep body straight from head to heels. Lower chest toward the floor.',
        tip: 'The higher your feet, the more upper chest activation.',
      ),
      ExerciseStep(
        instruction:
            'Press back up to starting position. Complete all reps then rest.',
      ),
    ],
    commonMistakes: [
      'Unstable surface — use a sturdy chair or step',
      'Piking at hips — keep body straight',
    ],
    progression: 'Handstand Hold → Wall Handstand Push-Up',
    sets: 3,
    reps: '8–12',
    restSeconds: 75,
  ),

  const Exercise(
    id: 'pushup_diamond',
    name: 'Diamond Push-Up',
    emoji: '💎',
    muscleGroup: MuscleGroup.arms,
    difficulty: Difficulty.intermediate,
    equipment: [Equipment.none],
    whyItWorks:
        'Narrow hand position maximally loads the triceps brachii — the largest muscle in your arm — '
        'and inner chest. Triceps make up ~2/3 of arm size, making this essential for bigger arms.',
    steps: [
      ExerciseStep(
        instruction:
            'Form a diamond shape with thumbs and index fingers touching. '
            'Place hands at center of chest on the floor.',
      ),
      ExerciseStep(
        instruction:
            'Lower chest toward hands, keeping elbows pointing backward, not outward.',
        tip:
            'This is harder than standard push-ups — start with knee modification if needed.',
      ),
      ExerciseStep(
        instruction: 'Press up explosively, squeezing triceps at the top.',
      ),
    ],
    commonMistakes: [
      'Elbows flaring out — defeats the purpose',
      'Wrist pain — can use fists or push-up handles',
    ],
    progression: 'Add a pause at the bottom for 2 seconds',
    sets: 3,
    reps: '6–10',
    restSeconds: 75,
  ),

  // ─────────────────────────────────────────
  // BACK
  // ─────────────────────────────────────────
  const Exercise(
    id: 'inverted_row',
    name: 'Inverted Row (Table)',
    emoji: '🪑',
    muscleGroup: MuscleGroup.back,
    difficulty: Difficulty.beginner,
    equipment: [Equipment.none],
    whyItWorks:
        'The horizontal pulling motion targets the latissimus dorsi, rhomboids, and biceps — '
        'your "width" muscles. Most beginners neglect pulling movements, creating imbalance. '
        'This movement requires only a sturdy table.',
    steps: [
      ExerciseStep(
        instruction:
            'Lie under a sturdy table. Grip the edge with hands shoulder-width apart. '
            'Hang with arms extended, heels on the floor, body straight.',
      ),
      ExerciseStep(
        instruction:
            'Pull your chest up to the table edge, squeezing shoulder blades together.',
        tip: 'Think: "lead with your chest, not your chin."',
      ),
      ExerciseStep(
        instruction:
            'Lower slowly (2–3 seconds) back to start. This eccentric phase builds strength fast.',
      ),
    ],
    commonMistakes: [
      'Using an unstable table — test it first with bodyweight',
      'Chin leading — pull chest to bar',
      'Rushing the descent — the slow negative builds most muscle',
    ],
    progression:
        'Elevate feet → Add a pause at top → Use resistance band for extra load',
    sets: 3,
    reps: '8–12',
    restSeconds: 75,
  ),

  const Exercise(
    id: 'superman',
    name: 'Superman Hold',
    emoji: '🦸',
    muscleGroup: MuscleGroup.back,
    difficulty: Difficulty.beginner,
    equipment: [Equipment.none],
    whyItWorks:
        'Directly targets the erector spinae (lower back) and rear deltoids. '
        'A strong lower back protects against injury and improves posture — '
        'critical for lean individuals who often have anterior pelvic tilt.',
    steps: [
      ExerciseStep(
          instruction: 'Lie face down on the floor, arms extended overhead.'),
      ExerciseStep(
        instruction:
            'Simultaneously lift arms, chest, and legs off the floor by squeezing glutes and back.',
        tip:
            'Hold for 2–3 seconds at the top. Feel the contraction in your lower back.',
      ),
      ExerciseStep(
          instruction: 'Lower back down with control. That\'s one rep.'),
    ],
    commonMistakes: [
      'Only lifting upper body — legs should lift too',
      'Straining the neck — keep gaze down toward floor',
    ],
    progression: 'Alternating arm/leg → W-Superman → Band pull-apart at top',
    sets: 3,
    reps: '10–15',
    restSeconds: 45,
  ),

  // ─────────────────────────────────────────
  // SHOULDERS
  // ─────────────────────────────────────────
  const Exercise(
    id: 'pike_pushup',
    name: 'Pike Push-Up',
    emoji: '🔺',
    muscleGroup: MuscleGroup.shoulders,
    difficulty: Difficulty.intermediate,
    equipment: [Equipment.none],
    whyItWorks:
        'By forming an inverted V with your body, you shift the angle to mimic an overhead press — '
        'the primary shoulder builder. Targets all three deltoid heads with emphasis on the medial '
        'and anterior, which create the "boulder shoulder" width.',
    steps: [
      ExerciseStep(
        instruction:
            'Start in downward dog position: hips high, forming an inverted V. '
            'Hands shoulder-width apart.',
      ),
      ExerciseStep(
        instruction:
            'Lower the top of your head toward the floor between your hands, '
            'bending elbows outward.',
        tip:
            'The more vertical your torso, the more shoulder (less chest) activation.',
      ),
      ExerciseStep(
        instruction:
            'Press back up to starting position. Keep hips high throughout.',
      ),
    ],
    commonMistakes: [
      'Hips dropping — defeats the purpose',
      'Head hitting floor — controlled descent only',
    ],
    progression: 'Elevate feet on chair for wall headstand push-ups',
    sets: 3,
    reps: '6–10',
    restSeconds: 90,
  ),

  // ─────────────────────────────────────────
  // LEGS
  // ─────────────────────────────────────────
  const Exercise(
    id: 'squat_bodyweight',
    name: 'Bodyweight Squat',
    emoji: '🦵',
    muscleGroup: MuscleGroup.legs,
    difficulty: Difficulty.beginner,
    equipment: [Equipment.none],
    whyItWorks:
        'Squats are the king of lower body exercises, activating quads, glutes, hamstrings, '
        'and core simultaneously. Large muscle group training also triggers more testosterone and '
        'growth hormone release, benefiting overall muscle growth throughout your body.',
    steps: [
      ExerciseStep(
        instruction:
            'Stand with feet shoulder-width apart, toes slightly out (10–30°). '
            'Arms extended forward or crossed at chest.',
      ),
      ExerciseStep(
        instruction:
            'Push hips back and down, bending knees until thighs are parallel to the floor. '
            'Keep chest tall, knees tracking over toes.',
        tip:
            'If heels lift, place a small plate or book under them temporarily.',
      ),
      ExerciseStep(
        instruction:
            'Drive through heels to stand, squeezing glutes at the top.',
      ),
    ],
    commonMistakes: [
      'Knees caving inward — push knees outward',
      'Chest falling forward — keep torso upright',
      'Not reaching parallel — full range = full muscle activation',
    ],
    progression: 'Jump Squat → Bulgarian Split Squat → Pistol Squat negatives',
    sets: 3,
    reps: '15–20',
    restSeconds: 60,
  ),

  const Exercise(
    id: 'bulgarian_split',
    name: 'Bulgarian Split Squat',
    emoji: '🏋️',
    muscleGroup: MuscleGroup.legs,
    difficulty: Difficulty.intermediate,
    equipment: [Equipment.chair],
    whyItWorks:
        'Single-leg training corrects muscle imbalances and doubles the load per leg. '
        'Creates intense quad and glute activation comparable to barbell lunges. '
        'Increases balance, joint stability, and mobility simultaneously.',
    steps: [
      ExerciseStep(
        instruction:
            'Stand 2 feet in front of a chair. Place rear foot on the chair, laces down.',
      ),
      ExerciseStep(
        instruction:
            'Lower your back knee toward the floor until front thigh is parallel to floor. '
            'Keep front knee over foot.',
        tip: 'Lean torso slightly forward for more glute activation.',
      ),
      ExerciseStep(
        instruction:
            'Drive through front heel to return to start. Complete all reps, then switch legs.',
      ),
    ],
    commonMistakes: [
      'Front foot too close — knee goes past toes excessively',
      'Rushing — slow down for better muscle engagement',
    ],
    progression: 'Add water-filled backpack for resistance',
    sets: 3,
    reps: '8–12 each leg',
    restSeconds: 90,
  ),

  // ─────────────────────────────────────────
  // CORE
  // ─────────────────────────────────────────
  const Exercise(
    id: 'plank',
    name: 'Plank Hold',
    emoji: '📏',
    muscleGroup: MuscleGroup.core,
    difficulty: Difficulty.beginner,
    equipment: [Equipment.none],
    whyItWorks:
        'Isometric core training builds the transverse abdominis — your deep stabilizer muscle — '
        'which creates the "tight waist" look and protects your spine during heavy exercises. '
        'A strong core transfers force between upper and lower body in every movement.',
    steps: [
      ExerciseStep(
        instruction:
            'Forearms on floor, elbows under shoulders. Lift body into a straight line '
            'from head to heels.',
      ),
      ExerciseStep(
        instruction:
            'Hold position. Squeeze every muscle: glutes, quads, core, lats.',
        tip: 'Breathe steadily. Don\'t hold your breath.',
      ),
      ExerciseStep(
          instruction: 'When form breaks, stop. Quality over duration.'),
    ],
    commonMistakes: [
      'Hips too high or too low',
      'Holding breath',
      'Looking up — keep neutral neck',
    ],
    progression: 'RKC Plank → Plank with shoulder taps → Plank to push-up',
    sets: 3,
    reps: '30–60 sec',
    restSeconds: 45,
  ),

  const Exercise(
    id: 'dead_bug',
    name: 'Dead Bug',
    emoji: '🐛',
    muscleGroup: MuscleGroup.core,
    difficulty: Difficulty.beginner,
    equipment: [Equipment.none],
    whyItWorks:
        'Trains the core\'s primary function: anti-extension. By resisting lower back arching '
        'as limbs move, you build deep core stability. This prevents lower back pain and '
        'creates the foundation for every other exercise.',
    steps: [
      ExerciseStep(
        instruction:
            'Lie on back. Arms pointing to ceiling. Hips and knees at 90°.',
      ),
      ExerciseStep(
        instruction:
            'Slowly lower opposite arm and leg toward the floor, keeping lower back '
            'pressed into the ground.',
        tip: 'If your lower back lifts, you\'ve gone too far.',
      ),
      ExerciseStep(
        instruction:
            'Return to center and repeat on the other side. That\'s one rep.',
      ),
    ],
    commonMistakes: [
      'Lower back arching — press it firmly to floor',
      'Rushing — this is a slow, controlled exercise',
    ],
    progression: 'Add resistance band → Hold dumbbell in extended arm',
    sets: 3,
    reps: '8–10 each side',
    restSeconds: 45,
  ),

  // ─────────────────────────────────────────
  // FULL BODY
  // ─────────────────────────────────────────
  const Exercise(
    id: 'burpee',
    name: 'Burpee',
    emoji: '🌪️',
    muscleGroup: MuscleGroup.fullBody,
    difficulty: Difficulty.intermediate,
    equipment: [Equipment.none],
    whyItWorks:
        'Combines a squat, plank, push-up, and jump into one movement — burning maximum calories '
        'while building explosive power. For lean men wanting to add muscle WITHOUT fat, '
        'burpees keep you lean while building functional strength.',
    steps: [
      ExerciseStep(instruction: 'Stand upright.'),
      ExerciseStep(
          instruction:
              'Drop hands to floor, jump feet back into plank position.'),
      ExerciseStep(
          instruction: 'Perform one push-up (optional but recommended).'),
      ExerciseStep(
          instruction:
              'Jump feet forward to hands, then explode into a jump, arms overhead.'),
    ],
    commonMistakes: [
      'Collapsing in the plank phase — keep core tight',
      'Landing hard from jumps — absorb impact through soft knees',
    ],
    progression: 'Add push-up → Double push-up → Box jump burpee',
    sets: 3,
    reps: '8–12',
    restSeconds: 90,
  ),

  const Exercise(
    id: 'mountain_climber',
    name: 'Mountain Climber',
    emoji: '⛰️',
    muscleGroup: MuscleGroup.fullBody,
    difficulty: Difficulty.beginner,
    equipment: [Equipment.none],
    whyItWorks:
        'Dynamic core exercise that also elevates heart rate. Trains hip flexors, core stability, '
        'and shoulder endurance simultaneously. The constant plank position means you\'re building '
        'core strength even as you work cardiovascular fitness.',
    steps: [
      ExerciseStep(instruction: 'Start in high plank position.'),
      ExerciseStep(
        instruction:
            'Drive right knee toward chest, then quickly switch legs — '
            'as if running horizontally.',
        tip: 'Keep hips level. Don\'t let them rise when pulling the knee in.',
      ),
      ExerciseStep(
          instruction: 'Count each leg drive as one rep, or work for time.'),
    ],
    commonMistakes: [
      'Hips bouncing up',
      'Looking down — keep neutral spine',
    ],
    progression: 'Slower with pause at top → Cross-body mountain climbers',
    sets: 3,
    reps: '30–45 sec',
    restSeconds: 45,
  ),
];

Map<String, Exercise> get exerciseMap =>
    {for (final e in exerciseLibrary) e.id: e};
