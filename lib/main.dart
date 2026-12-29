import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/database/app_database.dart';
import 'data/repositories/repos.dart';
import 'models/app_state.dart';
import 'services/notification_service.dart';
import 'services/recognition_service.dart';
import 'theme/app_theme.dart';
import 'widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  runApp(const Bootstrap());
}

class _Loaded {
  final Repos repos;
  final AppState state;
  final NotificationService notifications;
  const _Loaded(this.repos, this.state, this.notifications);
}

/// Opens saved data before showing the app. If that fails it says so, and
/// never replaces the database with an empty one.
class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late Future<_Loaded> _future = _load();

  Future<_Loaded> _load() async {
    final repos = Repos(await AppDatabase.open());
    final state = await AppState.load(repos);
    final notifications = NotificationService();
    unawaited(
      notifications.init().then((_) {
        void sync() => unawaited(notifications.reschedule(repos));
        repos.addListener(sync);
        sync();
      }),
    );
    return _Loaded(repos, state, notifications);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _future,
    builder: (context, snap) {
      final d = snap.data;
      if (d != null) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: d.repos),
            ChangeNotifierProvider.value(value: d.state),
            Provider.value(value: d.notifications),
            Provider<FoodRecognitionService>(
              create: (_) => FoodRecognitionService.fromEnvironment(),
            ),
          ],
          child: const MuscleForgeApp(),
        );
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: Scaffold(
          body: snap.hasError
              ? SafeArea(
                  child: PageBody(
                    children: [
                      ErrorCard(
                        title: 'Your data could not be opened',
                        message:
                            'Nothing has been deleted. Try again. If this keeps happening, '
                            'restart your phone before reinstalling, because reinstalling removes your data.',
                        onRetry: () => setState(() => _future = _load()),
                      ),
                    ],
                  ),
                )
              : null,
        ),
      );
    },
  );
}
