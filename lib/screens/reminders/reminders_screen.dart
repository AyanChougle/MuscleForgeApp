import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../data/repositories/repos.dart';
import '../../models/profile.dart';
import '../../services/notification_service.dart';
import '../../widgets/common.dart';
import '../../widgets/data_view.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  static const _names = {
    'breakfast': 'Breakfast',
    'lunch': 'Lunch',
    'snack': 'Evening snack',
    'dinner': 'Dinner',
    'protein': 'Protein check',
  };

  String _show(String t) {
    final m = minutesOf(t);
    return clock(DateTime(2000, 1, 1, m ~/ 60, m % 60));
  }

  Future<String?> _pick(String current) async {
    final m = minutesOf(current);
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
    );
    return t == null ? null : hhmm(t.hour, t.minute);
  }

  Future<void> _master(bool on) async {
    final repos = context.read<Repos>();
    if (on && !await context.read<NotificationService>().requestPermission()) {
      if (mounted) {
        toast(context, 'Notifications are blocked. Allow them for MuscleForge in your phone settings.');
      }
      return;
    }
    if (!mounted) return;
    await guard(context, () => repos.profile.setSetting('reminders_on', on ? '1' : '0'));
  }

  Widget _row(ReminderSetting s, bool master) {
    final repos = context.read<Repos>();
    return InfoRow(
      title: _names[s.type]!,
      subtitle: s.type == 'protein'
          ? 'About ${_show(s.time)}, only if you are short'
          : 'About ${_show(s.time)}',
      onTap: () async {
        final t = await _pick(s.time);
        if (t != null && mounted) {
          await guard(context, () => repos.profile.saveReminder(ReminderSetting(s.type, s.enabled, t)));
        }
      },
      trailing: Switch(
        value: s.enabled,
        onChanged: master
            ? (v) => guard(
                context,
                () => repos.profile.saveReminder(ReminderSetting(s.type, v, s.time)),
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifications = context.read<NotificationService>();
    return Scaffold(
    appBar: AppBar(title: const Text('Reminders')),
    body: PageBody(
      children: [
        DataView(
          load: (r) async => (
            await r.profile.reminders(),
            await r.profile.settings(),
            await notifications.allowed(),
          ),
          builder: (context, d) {
            final (all, s, allowed) = d;
            final on = s['reminders_on'] == '1' && allowed;
            final from = s['quiet_start'] ?? '22:00', to = s['quiet_end'] ?? '07:00';
            Widget quiet(String label, String key, String v) => InfoRow(
              title: label,
              subtitle: _show(v),
              onTap: () async {
                final repos = context.read<Repos>();
                final t = await _pick(v);
                if (t != null && context.mounted) {
                  await guard(context, () => repos.profile.setSetting(key, t));
                }
              },
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                RowCard(
                  children: [
                    InfoRow(
                      title: 'All reminders',
                      subtitle: allowed
                          ? 'Notifications are allowed on this phone'
                          : 'Notifications are off for MuscleForge',
                      trailing: Switch(value: on, onChanged: _master),
                    ),
                  ],
                ),
                const SectionTitle('Meals'),
                RowCard(
                  children: [for (final t in const ['breakfast', 'lunch', 'snack', 'dinner']) _row(all[t]!, on)],
                ),
                const SectionTitle('Targets'),
                RowCard(children: [_row(all['protein']!, on)]),
                const SectionTitle('Quiet hours'),
                RowCard(children: [quiet('From', 'quiet_start', from), quiet('Until', 'quiet_end', to)]),
                const Note(
                  'A meal reminder is skipped once that meal is logged, and the protein check once you reach your target. '
                  'Nothing is sent in quiet hours. Android may delay reminders to save battery.',
                ),
              ],
            );
          },
        ),
      ],
    ),
  );
  }
}
