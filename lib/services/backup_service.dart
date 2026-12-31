import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../core/dates.dart';
import '../data/database/app_database.dart';
import '../data/repositories/repos.dart';
import '../data/seed/food_seed.dart';

class BackupException implements Exception {
  final String message;
  const BackupException(this.message);
}

class BackupFile {
  final DateTime createdAt;
  final int schema;
  final Map<String, List<Map<String, Object?>>> tables;
  const BackupFile(this.createdAt, this.schema, this.tables);
  int count(String t) => tables[t]?.length ?? 0;
}

class BackupService {
  final Repos repos;
  BackupService(this.repos);

  /// Photos waiting to be checked stay on the phone and are not exported.
  static final _tables = AppDatabase.tables.where((t) => t != 'recognition_drafts').toList();

  Future<Uint8List> create() async {
    final data = <String, Object?>{};
    await repos.db.transaction((tx) async {
      for (final t in _tables) {
        data[t] = await tx.query(t);
      }
    });
    return Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'app': 'MuscleForge',
          'schema': AppDatabase.version,
          'created_at': DateTime.now().toUtc().toIso8601String(),
          'sha256': _hash(data),
          'data': data,
        }),
      ),
    );
  }

  static String _hash(Object? data) => sha256.convert(utf8.encode(jsonEncode(data))).toString();

  /// Checks a file completely before anything on the phone is touched.
  BackupFile read(Uint8List bytes) {
    final Map<String, dynamic> j;
    try {
      j = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    } catch (_) {
      throw const BackupException('This is not a MuscleForge backup file.');
    }
    if (j['app'] != 'MuscleForge' || j['data'] is! Map || j['schema'] is! int) {
      throw const BackupException('This is not a MuscleForge backup file.');
    }
    if (j['schema'] as int > AppDatabase.version) {
      throw const BackupException('This backup is from a newer version. Update the app first.');
    }
    if (j['sha256'] != _hash(j['data'])) {
      throw const BackupException('This backup is damaged or was changed, so it was not used.');
    }
    final data = j['data'] as Map<String, dynamic>;
    try {
      return BackupFile(DateTime.parse(j['created_at'] as String).toLocal(), j['schema'] as int, {
        for (final t in _tables)
          t: [
            for (final r in data[t] as List? ?? const [])
              Map<String, Object?>.from(r as Map),
          ],
      });
    } catch (_) {
      throw const BackupException('This backup could not be read.');
    }
  }

  /// Replaces all data in one transaction. If any row fails, nothing changes.
  Future<void> restore(BackupFile b) async {
    if (b.count('users') != 1 || b.count('nutrition_targets') == 0) {
      throw const BackupException('This backup has no profile in it.');
    }
    await repos.db.transaction((tx) async {
      for (final t in _tables.reversed) {
        await tx.delete(t);
      }
      for (final t in _tables) {
        final batch = tx.batch();
        for (final r in b.tables[t]!) {
          batch.insert(t, r);
        }
        await batch.commit(noResult: true);
      }
      // Older backups do not know the newer starter foods and portions.
      if (b.schema < AppDatabase.version) await syncSeedFoods(tx);
    });
    repos.changed();
  }

  Future<Uint8List> diaryCsv(DateTime from, DateTime to) async {
    final rows = await repos.db.query(
      'food_logs',
      where: 'local_date BETWEEN ? AND ?',
      whereArgs: [dayKey(from), dayKey(to)],
      orderBy: 'local_date, logged_at',
    );
    return _csv(
      ['date', 'meal', 'food', 'quantity', 'unit', 'grams', 'kcal', 'protein_g', 'carbs_g', 'fat_g', 'status'],
      [
        for (final r in rows)
          [
            for (final k in const [
              'local_date', 'meal_type', 'food_name_snapshot', 'quantity', 'unit', 'grams', //
              'calories', 'protein', 'carbs', 'fat', 'estimation_status',
            ])
              r[k],
          ],
      ],
    );
  }

  Future<Uint8List> weightCsv() async => _csv(
    ['date', 'weight_kg', 'note'],
    [
      for (final w in (await repos.profile.weights()).reversed)
        [dayKey(w.day), w.kg.toStringAsFixed(2), w.note],
    ],
  );

  static Uint8List _csv(List<String> head, List<List<Object?>> rows) => Uint8List.fromList(
    utf8.encode('\uFEFF${[head, ...rows].map((r) => r.map(csvCell).join(',')).join('\r\n')}\r\n'),
  );
}

/// Quotes a cell when needed, and stops text from running as a spreadsheet
/// formula.
String csvCell(Object? v) {
  if (v == null) return '';
  if (v is num) return v is double ? double.parse(v.toStringAsFixed(2)).toString() : '$v';
  var s = '$v';
  if (s.startsWith(RegExp(r'[=+\-@\t\r]'))) s = "'$s";
  return s.contains(RegExp(r'[",\r\n]')) ? '"${s.replaceAll('"', '""')}"' : s;
}
