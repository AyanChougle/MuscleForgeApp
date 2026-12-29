import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/repositories/repos.dart';
import 'models/app_state.dart';
import 'screens/analytics/progress_screen.dart';
import 'screens/diary/diary_screen.dart';
import 'screens/food_logging/food_log_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/onboarding/setup_screen.dart';
import 'screens/training/training_screen.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

class MuscleForgeApp extends StatelessWidget {
  const MuscleForgeApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'MuscleForge',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: context.select<AppState, bool>((s) => s.needsSetup)
        ? const SetupScreen()
        : const MainNav(),
  );
}

enum AppTab { home, exercises, nutrition, progress }

class MainNav extends StatefulWidget {
  const MainNav({super.key});

  static void go(BuildContext context, AppTab tab) =>
      context.findAncestorStateOfType<_MainNavState>()?._select(tab.index);

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> with WidgetsBindingObserver {
  int _index = 0;
  final _visited = {0};
  DateTime _openedOn = DateTime.now();
  NotificationService? _notifications;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _notifications = context.read<NotificationService?>();
    _notifications?.onOpen = () {
      if (mounted) {
        unawaited(
          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const FoodLogScreen())),
        );
      }
    };
  }

  @override
  void dispose() {
    _notifications?.onOpen = null;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// A new day needs fresh totals and a fresh reminder schedule.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final now = DateTime.now();
    if (state == AppLifecycleState.resumed && !DateUtils.isSameDay(now, _openedOn)) {
      _openedOn = now;
      context.read<Repos>().changed();
    }
  }

  void _select(int i) => setState(() {
    _index = i;
    _visited.add(i);
  });

  static const _screens = [HomeScreen(), TrainingScreen(), DiaryScreen(), ProgressScreen()];

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _index == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _select(0);
    },
    child: Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          for (final (i, s) in _screens.indexed) _visited.contains(i) ? s : const SizedBox(),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.divider)),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Exercises'),
            NavigationDestination(icon: Icon(Icons.restaurant), label: 'Nutrition'),
            NavigationDestination(icon: Icon(Icons.trending_up), label: 'Progress'),
          ],
        ),
      ),
    ),
  );
}
