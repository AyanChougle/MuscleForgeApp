import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../data/repositories/repos.dart';
import '../../services/backup_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _busy = false;
  BackupService get _service => BackupService(context.read<Repos>());

  Future<void> _run(Future<void> Function() job) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await job();
    } on BackupException catch (e) {
      if (mounted) toast(context, e.message);
    } catch (e, s) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: s));
      if (mounted) toast(context, 'That did not work. Your data was not changed.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _write(String name, Uint8List bytes) async =>
      await FilePicker.platform.saveFile(fileName: name, bytes: bytes) != null;

  Future<void> _backup() => _run(() async {
    final repos = context.read<Repos>();
    final now = DateTime.now();
    if (await _write('muscleforge-${dayKey(now)}.json', await _service.create())) {
      await repos.profile.setSetting('last_backup', now.toIso8601String());
      if (mounted) toast(context, 'Backup saved');
    }
  });

  Future<void> _restore() => _run(() async {
    final service = _service;
    final picked = await FilePicker.platform.pickFiles(withData: true);
    final bytes = picked?.files.single.bytes;
    if (bytes == null || !mounted) return;
    final b = service.read(bytes);
    final ok = await confirm(
      context,
      'Replace all data on this phone?',
      'Backup from ${longDate(b.createdAt)} ${b.createdAt.year}: ${b.count('food_logs')} food entries, '
          '${b.count('weight_logs')} weights, ${b.count('workout_logs')} workouts.\n\n'
          'Everything now in the app will be replaced. A copy is kept inside the app first.',
      'Replace',
    );
    if (!ok) return;
    final dir = await getApplicationDocumentsDirectory();
    await File(p.join(dir.path, 'before-restore.json')).writeAsBytes(await service.create(), flush: true);
    await service.restore(b);
    if (mounted) toast(context, 'Backup restored');
  });

  Future<void> _undoRestore() => _run(() async {
    final service = _service;
    final f = File(p.join((await getApplicationDocumentsDirectory()).path, 'before-restore.json'));
    if (!await f.exists()) throw const BackupException('There is no earlier copy.');
    final b = service.read(await f.readAsBytes());
    if (!mounted ||
        !await confirm(
          context,
          'Go back to the earlier copy?',
          'This returns the data you had before the last restore, from ${longDate(b.createdAt)}.',
          'Go back',
        )) {
      return;
    }
    await service.restore(b);
    if (mounted) toast(context, 'Earlier data returned');
  });

  Future<void> _diary() => _run(() async {
    final today = dateOnly(DateTime.now());
    final service = _service;
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: today,
      initialDateRange: DateTimeRange(start: addDays(today, -29), end: today),
    );
    if (r == null) return;
    if (await _write('muscleforge-diary.csv', await service.diaryCsv(r.start, r.end)) && mounted) {
      toast(context, 'Diary exported');
    }
  });

  Future<void> _weights() => _run(() async {
    if (await _write('muscleforge-weight.csv', await _service.weightCsv()) && mounted) {
      toast(context, 'Weight history exported');
    }
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Backup and export')),
    body: PageBody(
      children: [
        const Panel(
          spacing: 4,
          children: [
            Text('Your data lives on this phone', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            Note(
              'If you uninstall the app or lose the phone, anything not backed up may be gone.',
              color: AppTheme.onPanelMuted,
            ),
          ],
        ),
        const SectionTitle('Backup'),
        FilledButton(onPressed: _busy ? null : _backup, child: const Text('Save a backup file')),
        OutlinedButton(onPressed: _busy ? null : _restore, child: const Text('Restore from a file')),
        const Note('Restoring shows what the file contains and asks before replacing anything.'),
        const SectionTitle('Export and recovery'),
        RowCard(
          children: [
            InfoRow(title: 'Food diary', subtitle: 'CSV, any date range', onTap: _busy ? null : _diary),
            InfoRow(title: 'Weight history', subtitle: 'CSV', onTap: _busy ? null : _weights),
            InfoRow(
              title: 'Undo the last restore',
              subtitle: 'Uses the copy kept inside the app',
              onTap: _busy ? null : _undoRestore,
            ),
          ],
        ),
        const Note('Backup and export files are not encrypted. Keep them somewhere private.'),
      ],
    ),
  );
}
