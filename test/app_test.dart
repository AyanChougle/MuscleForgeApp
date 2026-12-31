import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muscle_forge/app.dart';
import 'package:muscle_forge/core/dates.dart';
import 'package:muscle_forge/data/exercise_data.dart';
import 'package:muscle_forge/data/repositories/repos.dart';
import 'package:muscle_forge/data/workout_data.dart';
import 'package:muscle_forge/models/app_state.dart';
import 'package:muscle_forge/screens/diary/accuracy_screen.dart';
import 'package:muscle_forge/screens/diary/diary_screen.dart';
import 'package:muscle_forge/screens/exercise_detail_screen.dart';
import 'package:muscle_forge/screens/exercise_library_screen.dart';
import 'package:muscle_forge/screens/food_database/custom_food_screen.dart';
import 'package:muscle_forge/screens/food_database/food_database_screen.dart';
import 'package:muscle_forge/screens/food_database/recipe_screen.dart';
import 'package:muscle_forge/screens/food_logging/food_detail_screen.dart';
import 'package:muscle_forge/screens/food_logging/food_log_screen.dart';
import 'package:muscle_forge/screens/food_logging/photo_screen.dart';
import 'package:muscle_forge/screens/food_logging/voice_screen.dart';
import 'package:muscle_forge/screens/nutrition_screen.dart';
import 'package:muscle_forge/screens/profile/backup_screen.dart';
import 'package:muscle_forge/screens/profile/details_screen.dart';
import 'package:muscle_forge/screens/profile/goals_screen.dart';
import 'package:muscle_forge/screens/profile/profile_screen.dart';
import 'package:muscle_forge/screens/reminders/reminders_screen.dart';
import 'package:muscle_forge/screens/training/workout_session_screen.dart';
import 'package:muscle_forge/screens/weight/weight_entry_screen.dart';
import 'package:muscle_forge/services/notification_service.dart';
import 'package:muscle_forge/services/recognition_service.dart';
import 'package:muscle_forge/theme/app_theme.dart';
import 'package:provider/provider.dart';

import 'database_test.dart' show entry, openTestRepos;

Widget wrap(Repos r, AppState s, Widget child) => MultiProvider(
  providers: [
    ChangeNotifierProvider.value(value: r),
    ChangeNotifierProvider.value(value: s),
    Provider(create: (_) => NotificationService()),
    Provider<FoodRecognitionService>(create: (_) => HttpRecognitionService('')),
  ],
  child: child,
);

/// Lets real database work finish, then draws the result.
Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await t.pump(const Duration(milliseconds: 120));
  }
}

void size(WidgetTester t, double w, double h, [double text = 1]) {
  t.view
    ..physicalSize = Size(w, h)
    ..devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<(Repos, AppState)> start(WidgetTester t, {bool setUp = true, bool logged = false}) async {
  final r = (await t.runAsync(() => openTestRepos(setUp: setUp)))!;
  if (logged) {
    await t.runAsync(() async {
      final today = dateOnly(DateTime.now());
      final paneer = (await r.foods.search(query: 'paneer')).first;
      for (var i = 0; i < 4; i++) {
        await r.logs.add(entry(addDays(today, -i), foodId: paneer.id));
        await r.logs.setComplete(addDays(today, -i), true);
      }
    });
  }
  final s = (await t.runAsync(() => AppState.load(r)))!;
  addTearDown(() async {
    s.dispose();
    await r.db.close();
  });
  return (r, s);
}

void main() {
  testWidgets('photo buttons stay hidden until a server is set', (t) async {
    size(t, 390, 1800);
    final (r, s) = await start(t);
    await t.pumpWidget(wrap(r, s, const MuscleForgeApp()));
    await settle(t);
    expect(find.text('Voice log'), findsOneWidget);
    expect(find.text('Scan meal'), findsNothing);
  });

  testWidgets('first run sets up a profile and opens Home', (t) async {
    size(t, 390, 1600);
    final (r, s) = await start(t, setUp: false);
    await t.pumpWidget(wrap(r, s, const MuscleForgeApp()));
    await settle(t);
    await t.enterText(find.widgetWithText(TextFormField, 'Your name'), 'Ayan');
    await t.enterText(find.widgetWithText(TextFormField, 'Current weight'), '65');
    await t.pump();
    await t.tap(find.text('Start using MuscleForge'));
    await settle(t);
    expect(find.text("Today's performance"), findsOneWidget);
    expect(find.text('2,600'), findsOneWidget);
  });

  testWidgets('a food can be added and shows in the totals', (t) async {
    size(t, 390, 1800);
    final (r, s) = await start(t);
    await t.pumpWidget(wrap(r, s, const MuscleForgeApp()));
    await settle(t);
    await t.tap(find.text('Add food'));
    await settle(t);
    await t.enterText(find.byType(TextField).first, 'paneer');
    await settle(t);
    await t.tap(find.text('Paneer'));
    await settle(t);
    expect(find.text('Per 100 g'), findsOneWidget);
    await t.tap(find.textContaining('Add to '));
    await settle(t);
    await t.runAsync(() async {
      final log = (await r.logs.forDay(DateTime.now())).single;
      expect(log.nutrients.calories, closeTo(283, 0.01));
    });
  });

  testWidgets('a workout is saved once', (t) async {
    size(t, 390, 1800);
    final (r, s) = await start(t);
    await t.pumpWidget(wrap(r, s, const MuscleForgeApp()));
    await settle(t);
    await t.tap(find.text('Start'));
    await settle(t);
    await t.tap(find.text('Start workout'));
    await t.pump();
    await t.tap(find.text('1').first);
    await t.pump();
    await t.tap(find.text('Finish workout'));
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('Finish'));
    await settle(t);
    expect(s.totalWorkoutsCompleted, 1);
    expect(s.completedWorkouts.single.setsCompleted, 1);
  });

  // Any overflow or build error fails these.
  for (final (w, h, text) in const [(390.0, 844.0, 1.0), (320.0, 640.0, 1.0), (360.0, 740.0, 2.0)]) {
    testWidgets('all tabs lay out at ${w.toInt()} wide, text x$text', (t) async {
      size(t, w, h, text);
      final (r, s) = await start(t, logged: true);
      await t.pumpWidget(wrap(r, s, const MuscleForgeApp()));
      await settle(t);
      for (final tab in ['Exercises', 'Nutrition', 'Progress']) {
        await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)));
        await settle(t);
        expect(t.takeException(), isNull, reason: tab);
      }
      for (final x in ['Weight', 'Programme']) {
        await t.tap(find.text(x).first);
        await settle(t);
        expect(t.takeException(), isNull, reason: x);
      }
    });

    testWidgets('inner screens lay out at ${w.toInt()} wide, text x$text', (t) async {
      size(t, w, h, text);
      final (r, s) = await start(t, logged: true);
      final food = (await t.runAsync(() => r.foods.search(query: 'biryani, chicken')))!.first;
      final screens = <Widget>[
        const FoodLogScreen(),
        const FoodDatabaseScreen(),
        const RecipeScreen(),
        const VoiceScreen(),
        const PhotoScreen(),
        const ProfileScreen(),
        const GoalsScreen(),
        const BackupScreen(),
        const RemindersScreen(),
        const PrivacyScreen(),
        const NutritionScreen(),
        FoodDetailScreen(food: food),
        const CustomFoodScreen(),
        const DiaryScreen(),
        const WeightEntryScreen(),
        DetailsScreen(profile: s.profile!),
        WorkoutSessionScreen(session: twelveWeekProgram.first.sessions.first),
        const ExerciseLibraryScreen(),
        const AccuracyScreen(),
        ExerciseDetailScreen(exercise: exerciseLibrary.first),
      ];
      for (final x in screens) {
        await t.pumpWidget(
          wrap(r, s, MaterialApp(key: ValueKey(x.runtimeType), theme: AppTheme.light, home: x)),
        );
        await settle(t);
        expect(t.takeException(), isNull, reason: '${x.runtimeType}');
      }
    });
  }

  testWidgets('tap targets and labels meet the guidelines', (t) async {
    size(t, 390, 1800);
    final handle = t.ensureSemantics();
    final (r, s) = await start(t, logged: true);
    await t.pumpWidget(wrap(r, s, const MuscleForgeApp()));
    await settle(t);
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
