import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/format.dart';
import '../../data/repositories/repos.dart';
import '../../models/app_state.dart';
import '../../services/recognition_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/data_view.dart';
import '../reminders/reminders_screen.dart';
import '../weight/weight_entry_screen.dart';
import 'backup_screen.dart';
import 'details_screen.dart';
import 'goals_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _diets = {
    'all': 'No restriction',
    'eggetarian': 'Vegetarian with eggs',
    'vegetarian': 'Vegetarian',
  };

  Future<void> _diet(BuildContext context, String current) async {
    final repos = context.read<Repos>();
    final v = await showModalBottomSheet<String>(
      context: context,
      builder: (c) => SafeArea(
        child: PageBody(
          children: [
            const SectionTitle('Which foods should search show?'),
            ChoicePills<String>(
              choices: [for (final e in _diets.entries) Choice(e.key, e.value)],
              selected: current,
              onChanged: (v) => Navigator.pop(c, v),
            ),
            const Note(
              'This hides whole categories. It is not an allergy filter, so always check ingredients yourself.',
            ),
          ],
        ),
      ),
    );
    if (v != null && context.mounted) await guard(context, () => repos.profile.setSetting('diet', v));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final p = app.profile;
    if (p == null) return const Scaffold(body: LoadingBlocks());
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: PageBody(
        children: [
          Row(
            spacing: 14,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: AppTheme.textPrimary,
                foregroundColor: Colors.white,
                child: Text(p.initials, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                    Note('${p.goal.label}, week ${app.currentWeek} of 12'),
                  ],
                ),
              ),
            ],
          ),
          DataView(
            load: (r) async {
              final today = dateOnly(DateTime.now());
              final all = await r.profile.reminders();
              return (
                await r.profile.weights(),
                await r.profile.targetFor(today),
                await r.profile.settings(),
                all.values.where((x) => x.enabled).length,
              );
            },
            builder: (context, d) {
              final (weights, target, settings, reminders) = d;
              final w = weights.firstOrNull;
              final diet = settings['diet'] ?? 'all';
              final backup = DateTime.tryParse(settings['last_backup'] ?? '');
              String or(num? v, String unit) => v == null ? 'Not set' : '${trim1(v)}$unit';
              void details() => open<void>(context, DetailsScreen(profile: p));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  const SectionTitle('Your details'),
                  RowCard(
                    children: [
                      InfoRow(title: 'Name', subtitle: p.name, onTap: details),
                      InfoRow(title: 'Birth year', subtitle: '${p.birthYear ?? 'Not set'}', onTap: details),
                      InfoRow(title: 'Height', subtitle: or(p.heightCm, ' cm'), onTap: details),
                      InfoRow(
                        title: 'Weight',
                        subtitle: w == null
                            ? 'Not set'
                            : '${w.shown.toStringAsFixed(1)} ${w.unit}, ${longDate(w.day)}',
                        onTap: () => open<void>(context, WeightEntryScreen(unit: w?.unit ?? 'kg')),
                      ),
                    ],
                  ),
                  const SectionTitle('Goals'),
                  RowCard(
                    children: [
                      InfoRow(
                        title: 'Nutrition goals',
                        subtitle: '${whole(target.calories)} kcal, ${whole(target.protein)} g protein',
                        onTap: () => open<void>(context, const GoalsScreen()),
                      ),
                      InfoRow(title: 'Goal weight', subtitle: or(p.goalWeightKg, ' kg'), onTap: details),
                    ],
                  ),
                  const SectionTitle('App'),
                  RowCard(
                    children: [
                      InfoRow(
                        title: 'Food preference',
                        subtitle: _diets[diet] ?? _diets['all'],
                        onTap: () => _diet(context, diet),
                      ),
                      InfoRow(
                        title: 'Reminders',
                        subtitle: settings['reminders_on'] == '1' ? '$reminders on' : 'Off',
                        onTap: () => open<void>(context, const RemindersScreen()),
                      ),
                      InfoRow(
                        title: 'Backup and export',
                        subtitle: backup == null
                            ? 'No backup saved yet'
                            : 'Last backup ${longDate(backup)} ${backup.year}',
                        onTap: () => open<void>(context, const BackupScreen()),
                      ),
                      InfoRow(
                        title: 'Privacy',
                        subtitle: 'What stays on this phone',
                        onTap: () => open<void>(context, const PrivacyScreen()),
                      ),
                      InfoRow(
                        title: 'Licences',
                        onTap: () => showLicensePage(context: context, applicationName: 'MuscleForge'),
                      ),
                    ],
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

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Privacy')),
    body: PageBody(
      children: [
        RowCard(
          children: [
            const InfoRow(
              title: 'Your data',
              subtitle: 'Meals, weight, workouts and settings are stored in the app on this phone. There is no account and no tracking.',
            ),
            const InfoRow(
              title: 'Voice',
              subtitle: "Your phone's own speech service listens only while you record. It may use the internet, depending on your phone.",
            ),
            if (context.read<FoodRecognitionService>().isConfigured)
              const InfoRow(
              title: 'Food photos',
              subtitle: 'Photos stay on this phone. One is sent only after you agree and tap Estimate, with location data removed.',
            ),
            const InfoRow(
              title: 'Backups',
              subtitle: 'Backup and export files are not encrypted. Keep them somewhere private.',
            ),
          ],
        ),
      ],
    ),
  );
}
