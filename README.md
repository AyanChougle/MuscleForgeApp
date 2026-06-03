# 💪 MuscleForge — Flutter Fitness App

A complete home fitness app for lean men who want to build muscle on a budget. Dark industrial aesthetic with electric orange accents.

---

## 📁 FILE STRUCTURE

```
muscle_forge/
├── lib/
│   ├── main.dart                          ← App entry, navigation shell
│   ├── theme/
│   │   └── app_theme.dart                 ← Colors, typography (Barlow + Source Code Pro)
│   ├── models/
│   │   ├── exercise.dart                  ← Exercise, ExerciseStep data models
│   │   ├── meal.dart                      ← Meal, Ingredient, DayMealPlan models
│   │   ├── workout.dart                   ← WorkoutSession, WeeklyProgram models
│   │   └── app_state.dart                 ← ChangeNotifier: week, weight, completions
│   ├── data/
│   │   ├── exercise_data.dart             ← 11 exercises with full science + form cues
│   │   ├── nutrition_data.dart            ← 7 meals + weekly plan + 5 science principles
│   │   └── workout_data.dart              ← 5-week program structure + milestones
│   └── screens/
│       ├── home_screen.dart               ← Dashboard: week status, session cards
│       ├── exercise_library_screen.dart   ← Filterable exercise grid
│       ├── exercise_detail_screen.dart    ← Full exercise breakdown (steps/mistakes/science)
│       ├── workout_detail_screen.dart     ← Active workout: timer, set tracker, rest timer
│       ├── nutrition_screen.dart          ← 3-tab: meal plan / library / science
│       └── progress_screen.dart          ← Roadmap, milestones, weight adjuster
├── pubspec.yaml
└── README.md
```

---

## 🚀 SETUP INSTRUCTIONS

### 1. Prerequisites
```bash
# Install Flutter SDK from https://flutter.dev/docs/get-started/install
flutter --version   # Requires Flutter 3.10+, Dart 3.0+

# Android: Install Android Studio + set up AVD emulator
# iOS: Install Xcode (Mac only) + Simulator
```

### 2. Create the Project
```bash
flutter create muscle_forge
cd muscle_forge
```

### 3. Copy Files
- Replace the contents of `lib/` with all files provided
- Replace `pubspec.yaml` with the provided version

### 4. Install Dependencies
```bash
flutter pub get
```

### 5. Run the App
```bash
# List available devices
flutter devices

# Run on Android emulator
flutter run

# Run on specific device
flutter run -d <device-id>

# Run in release mode (faster)
flutter run --release
```

---

## 📱 SCREENS OVERVIEW

### 🏠 Home Screen (`home_screen.dart`)
- **Header**: App name, current week badge, user greeting, phase name
- **Progress card**: 12-week bar with Foundation/Build/Intensify markers
- **Stats row**: This week's workouts / total sessions / daily protein target
- **Phase description**: What to focus on this week (from `workout_data.dart`)
- **Session cards**: Tap any session → `WorkoutDetailScreen`
- **Science tip**: Rotating education card at bottom

### 🏋️ Exercise Library (`exercise_library_screen.dart`)
- **Filter chips**: Scroll horizontally to filter by muscle group
- **Exercise cards**: Emoji icon, name, muscle/difficulty chips, sets×reps, equipment emoji
- **Tap any card** → `ExerciseDetailScreen`

### 📋 Exercise Detail (`exercise_detail_screen.dart`)
- **Hero header**: Large emoji + exercise name gradient banner
- **Tags row**: Muscle group, difficulty, equipment status, sets×reps
- **🔬 Why It Works**: Science explanation in green card
- **📸 Visual Guide**: Placeholder for video player integration (see below)
- **Step-by-step**: Numbered steps with golden tip callouts
- **⚠️ Common Mistakes**: Red warning cards
- **⬆️ Progression**: What to do when this gets easy

### 🍚 Nutrition Screen (`nutrition_screen.dart`)
- **Tab 1 - Meal Plan**: Personal targets + day selector + expandable meal cards with ingredients + instructions + science
- **Tab 2 - Meal Library**: All meals organized by type
- **Tab 3 - Science**: 5 nutrition principles with science explanations

### ⏱️ Workout Session (`workout_detail_screen.dart`)
- **Timer card**: Start button → live stopwatch
- **Exercise cards**: Each exercise with set trackers (tap to mark done)
- **Rest timer**: Tap "Rest 60s" → countdown overlay
- **Finish button**: Marks workout complete in AppState, pops dialog

### 📈 Progress Screen (`progress_screen.dart`)
- **Profile card**: Avatar, name, phase, key stats
- **12-week roadmap**: Grid of 12 weeks (✓ for past, highlighted for current)
- **Milestones**: Week 4/8/12 achievement cards
- **Weight adjuster**: Slider updates protein/calorie targets live

---

## 🔧 ADDING REAL EXERCISES

### Add to `lib/data/exercise_data.dart`:
```dart
Exercise(
  id: 'your_unique_id',
  name: 'Exercise Name',
  emoji: '🏋️',
  muscleGroup: MuscleGroup.chest,
  difficulty: Difficulty.intermediate,
  equipment: [Equipment.none],
  whyItWorks: 'Scientific explanation...',
  steps: [
    ExerciseStep(
      instruction: 'Step description',
      tip: 'Optional pro tip',
    ),
  ],
  commonMistakes: ['Mistake 1', 'Mistake 2'],
  progression: 'Next harder variation',
  sets: 3,
  reps: '8–12',
  restSeconds: 75,
),
```

---

## 🎬 ADDING VIDEO DEMOS

Replace the placeholder in `exercise_detail_screen.dart`:

```yaml
# pubspec.yaml
dependencies:
  video_player: ^2.8.1
  chewie: ^1.7.1  # Better video controls
```

```dart
// In ExerciseDetailScreen, replace the placeholder Container:
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

// Add to state:
VideoPlayerController? _controller;

// In the Visual Guide section:
Chewie(
  controller: ChewieController(
    videoPlayerController: VideoPlayerController.asset(
      'assets/videos/${exercise.id}.mp4',
    ),
    aspectRatio: 16 / 9,
    autoPlay: false,
    looping: true,
  ),
),
```

---

## 💾 ADDING PERSISTENCE

Add `shared_preferences` to save workout completions:

```dart
// In app_state.dart
import 'package:shared_preferences/shared_preferences.dart';

Future<void> saveToPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt('currentWeek', _currentWeek);
  await prefs.setInt('totalWorkouts', _totalWorkoutsCompleted);
  await prefs.setDouble('weightKg', _weightKg);
}

Future<void> loadFromPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  _currentWeek = prefs.getInt('currentWeek') ?? 1;
  _totalWorkoutsCompleted = prefs.getInt('totalWorkouts') ?? 0;
  _weightKg = prefs.getDouble('weightKg') ?? 65.0;
  notifyListeners();
}
```

Call `loadFromPrefs()` in `initState` of `MainNav`.

---

## 🎨 CUSTOMIZING THE THEME

All colors in `lib/theme/app_theme.dart`:
```dart
static const Color bg = Color(0xFF0D0D0D);       // Main background
static const Color accent = Color(0xFFFF5722);    // Orange accent - change this!
static const Color success = Color(0xFF4CAF50);   // Green for completions
```

Change fonts by modifying `GoogleFonts.barlow(...)` → `GoogleFonts.oswald(...)` etc.

---

## 📦 KEY DEPENDENCIES EXPLAINED

| Package | Purpose |
|---|---|
| `google_fonts` | Barlow (headings) + Source Code Pro (body) |
| `provider` | State management for AppState |
| `fl_chart` | Future progress graphs |
| `percent_indicator` | Circular progress widgets |
| `flutter_animate` | Smooth reveal animations |
| `smooth_page_indicator` | Onboarding dot indicators |

---

## 🏗️ ARCHITECTURE

```
UI (Screens) → watches AppState (Provider)
                     ↕
              Data layer (pure Dart lists)
              exercise_data / nutrition_data / workout_data
```

**State**: `AppState extends ChangeNotifier` holds:
- `currentWeek` (1–12)
- `completedWorkouts` (list of CompletedWorkout)  
- `weightKg` (for calculating protein/calorie targets)

**Data**: All exercises, meals, and programs are pure Dart constants — no database needed. For 100+ exercises, consider SQLite via `sqflite`.

---

## 🔮 NEXT FEATURES TO ADD

1. **Onboarding flow** — collect name, weight, goal
2. **Body photo comparison** — before/after with `image_picker`
3. **Push notifications** — workout reminders via `flutter_local_notifications`
4. **Offline video downloads** — cache YouTube/server videos
5. **Community leaderboard** — Firebase integration
6. **Custom meal builder** — let users add own recipes
7. **Rep counter** — camera-based rep counting with ML Kit
8. **Spotify/music integration** — workout playlist control

---

*Built with Flutter 3.x | Dark Industrial aesthetic | Budget fitness for real results*
