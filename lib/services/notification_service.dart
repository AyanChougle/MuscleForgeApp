import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/repositories/repos.dart';
import 'nutrition_service.dart';
import 'reminder_planner.dart';

class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  static const _snoozeId = 9000;
  bool _ready = false;
  Future<void> _queue = Future.value();

  /// Called when the user taps a reminder.
  VoidCallback? onOpen;

  Future<void> init() async {
    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: _handle,
      );
      _ready = true;
      final launch = await _plugin.getNotificationAppLaunchDetails();
      final r = launch?.notificationResponse;
      if (launch?.didNotificationLaunchApp == true && r != null) _handle(r);
    } catch (e) {
      debugPrint('Reminders unavailable: $e');
    }
  }

  void _handle(NotificationResponse r) {
    if (r.actionId == 'snooze') {
      final text = (r.payload ?? '').split('\n');
      final id = r.id;
      if (id != null) _plugin.cancel(id);
      _schedule(
        PlannedReminder(
          _snoozeId,
          DateTime.now().add(const Duration(hours: 1)),
          text.first.isEmpty ? 'MuscleForge' : text.first,
          text.length > 1 ? text[1] : '',
        ),
      );
    } else {
      onOpen?.call();
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<bool> allowed() async => _ready && (await _android?.areNotificationsEnabled() ?? true);

  Future<bool> requestPermission() async {
    if (!_ready) return false;
    final ios = _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) return await ios.requestPermissions(alert: true, sound: true) ?? false;
    return await _android?.requestNotificationsPermission() ?? false;
  }

  /// Rebuilds the schedule from saved data. Calls run one after another, so
  /// two quick changes cannot leave a mixed schedule.
  Future<void> reschedule(Repos repos) => _queue = _queue.then((_) => _run(repos));

  Future<void> _run(Repos repos) async {
    if (!_ready || await repos.profile.load() == null) return;
    try {
      final now = DateTime.now();
      final s = await repos.profile.settings();
      final logs = await repos.logs.forDay(now);
      final target = await repos.profile.targetFor(now);
      final eaten = logs.fold(Nutrients.zero, (a, l) => a + l.nutrients);
      final plan = planReminders(
        now: now,
        enabled: s['reminders_on'] == '1',
        settings: await repos.profile.reminders(),
        quietStart: s['quiet_start'] ?? '22:00',
        quietEnd: s['quiet_end'] ?? '07:00',
        loggedToday: logs.map((l) => l.meal).toSet(),
        proteinRemaining: NutritionService.remaining(target.protein, eaten.protein),
      );
      final keep = plan.map((p) => p.id).toSet();
      for (final p in await _plugin.pendingNotificationRequests()) {
        final snoozed = p.id == _snoozeId && s['reminders_on'] == '1';
        if (!keep.contains(p.id) && !snoozed) await _plugin.cancel(p.id);
      }
      for (final p in plan) {
        await _schedule(p);
      }
    } catch (e) {
      debugPrint('Could not schedule reminders: $e');
    }
  }

  /// Inexact on purpose: it needs no alarm permission, and the reminder
  /// screen says times are approximate.
  Future<void> _schedule(PlannedReminder p) => _plugin.zonedSchedule(
    p.id,
    p.title,
    p.body,
    tz.TZDateTime.from(p.at, tz.UTC),
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'reminders',
        'Meal and protein reminders',
        channelDescription: 'Reminders you turned on in MuscleForge',
        actions: [
          AndroidNotificationAction('open', 'Log food', showsUserInterface: true),
          AndroidNotificationAction('snooze', 'Snooze 1 hour', showsUserInterface: true),
        ],
      ),
      iOS: DarwinNotificationDetails(),
    ),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    payload: '${p.title}\n${p.body}',
  );
}
