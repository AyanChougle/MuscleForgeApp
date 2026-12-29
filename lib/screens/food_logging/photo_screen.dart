import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/format.dart';
import '../../core/ids.dart';
import '../../data/repositories/repos.dart';
import '../../models/food_log.dart';
import '../../services/meal_parser.dart';
import '../../services/recognition_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/data_view.dart';
import 'food_log_screen.dart';
import 'review.dart';

/// Photo logging. Photos stay on the phone until the user asks for an
/// estimate, and nothing counts until each food is confirmed.
class PhotoScreen extends StatefulWidget {
  final MealType? meal;
  final DateTime? day;
  const PhotoScreen({super.key, this.meal, this.day});

  @override
  State<PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends State<PhotoScreen> {
  late MealType _meal = widget.meal ?? MealType.forTime(DateTime.now());
  File? _photo;
  String? _draftId, _problem;
  bool _busy = false;
  List<ReviewItem> _items = [];
  List<RecognisedFood> _found = [];

  Future<void> _take(ImageSource source) async {
    try {
      final x = await ImagePicker().pickImage(source: source, maxWidth: 1280, maxHeight: 1280, imageQuality: 82);
      if (x == null || !mounted) return;
      final repos = context.read<Repos>();
      final dir = Directory(p.join((await getApplicationDocumentsDirectory()).path, 'meal_photos'));
      await dir.create(recursive: true);
      final id = newId();
      final file = await File(x.path).copy(p.join(dir.path, '$id.jpg'));
      await repos.logs.saveDraft(id, state: 'queued', photo: file.path);
      if (mounted) _use(id, file);
    } catch (_) {
      if (mounted) {
        setState(
          () => _problem = 'The photo could not be opened. Check that MuscleForge may use the camera.',
        );
      }
    }
  }

  void _use(String id, File f) => setState(() {
    _draftId = id;
    _photo = f;
    _items = [];
    _found = [];
    _problem = null;
  });

  Future<void> _estimate() async {
    final service = context.read<FoodRecognitionService>();
    final repos = context.read<Repos>();
    if ((await repos.profile.settings())['photo_consent'] != '1') {
      if (!mounted) return;
      final ok = await confirm(
        context,
        'Send this photo?',
        'The photo goes to the MuscleForge server and its AI provider to find foods. '
            'Location data is removed first.',
        'Send photo',
      );
      if (!ok) return;
      await repos.profile.setSetting('photo_consent', '1');
    }
    if (!mounted) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final found = await service.recognise(await _photo!.readAsBytes(), _draftId!);
      final foods = await repos.foods.search(limit: 5000);
      final items = [
        for (final f in found)
          () {
            final m = matchFoods(f.label.toLowerCase(), foods);
            return ReviewItem(
              heard: f.label,
              candidates: {
                ...m,
                for (final c in f.candidates) ...matchFoods(c.toLowerCase(), foods),
              }.toList(),
              food: m.length == 1 ? m.single : null,
              quantity: f.grams,
              confidence: f.confidence,
              level: f.level,
            );
          }(),
      ];
      if (!mounted) return;
      setState(() {
        _found = found;
        _items = items;
        if (items.isEmpty) _problem = 'No food was found in this photo. Add it by search instead.';
      });
    } on RecognitionException catch (e) {
      if (mounted) setState(() => _problem = e.message);
    } catch (_) {
      if (mounted) setState(() => _problem = 'The photo could not be read. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _discard(String id, String? path) async {
    await context.read<Repos>().logs.deleteDraft(id);
    if (path != null) {
      try {
        await File(path).delete();
      } on FileSystemException {
        // Already gone.
      }
    }
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    final day = widget.day ?? dateOnly(DateTime.now());
    final done = _items.where((i) => i.confirmed).toList();
    final ok = await guard(
      context,
      () => context.read<Repos>().logs.addAll([
        for (final i in done) i.toLog(_meal, day, InputMethod.photo),
      ]),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) _items = _items.where((i) => !i.confirmed).toList();
    });
    if (!ok) return;
    toast(context, 'Added to ${_meal.label.toLowerCase()}');
    if (_items.isEmpty) {
      await _discard(_draftId!, _photo?.path);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final configured = context.read<FoodRecognitionService>().isConfigured;
    final total = _items.fold(0.0, (a, i) => a + i.nutrients.calories);
    var low = 0.0, high = 0.0;
    for (final (i, f) in _found.indexed) {
      if (i < _items.length && _items[i].food != null) {
        low += _items[i].food!.per100g.forGrams(f.gramsLow).calories;
        high += _items[i].food!.per100g.forGrams(f.gramsHigh).calories;
      }
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Scan a meal')),
      body: PageBody(
        children: [
          if (_photo != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Image.file(
                  _photo!,
                  fit: BoxFit.cover,
                  semanticLabel: 'Your meal photo',
                  errorBuilder: (_, _, _) => const Center(child: Text('This photo is missing.')),
                ),
              ),
            ),
          if (!configured)
            const EmptyCard(
              title: 'Photo recognition is not connected yet',
              message:
                  'You can take a photo now and keep it as a reminder. '
                  'Log the food by search or voice until recognition is switched on.',
            ),
          if (_problem != null) Text(_problem!),
          if (_photo != null && _items.isEmpty) ...[
            if (configured)
              FilledButton(
                onPressed: _busy ? null : _estimate,
                child: Text(_busy ? 'Looking at your meal' : 'Estimate this meal'),
              )
            else
              FilledButton(
                onPressed: () => open<void>(context, FoodLogScreen(meal: _meal, day: widget.day)),
                child: const Text('Log it by search'),
              ),
          ],
          if (_items.isNotEmpty) ...[
            Panel(
              children: [
                Reading(
                  label: 'Estimated meal',
                  value: whole(total),
                  unit: 'kcal',
                  right: _found.length == _items.length && high > low
                      ? '${whole(low)} to ${whole(high)} likely'
                      : null,
                ),
                const Note(
                  'A photo cannot show oil, ghee or weight. Confirm each food before it counts.',
                  color: AppTheme.onPanelMuted,
                ),
              ],
            ),
            MealPills(selected: _meal, onChanged: (m) => setState(() => _meal = m)),
            for (final i in _items)
              ReviewCard(
                key: ObjectKey(i),
                item: i,
                onChanged: () => setState(() {}),
                onRemove: () => setState(() {
                  _items = _items.where((x) => x != i).toList();
                }),
              ),
          ],
          if (_items.isEmpty)
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _take(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Camera'),
                  ),
                ),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _take(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Gallery'),
                  ),
                ),
              ],
            ),
          DataView(
            load: (r) => r.logs.drafts(),
            builder: (context, drafts) {
              final others = drafts.where((d) => d['id'] != _draftId).toList();
              if (others.isEmpty) return const SizedBox();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  SectionTitle('Waiting to be checked', note: '${others.length}'),
                  RowCard(
                    children: [
                      for (final d in others)
                        () {
                          final at = DateTime.parse(d['created_at'] as String).toLocal();
                          final path = d['photo_path'] as String?;
                          return InfoRow(
                            title: 'Photo from ${shortDate(at)}, ${clock(at)}',
                            subtitle: 'Not counted in your totals',
                            onTap: path == null
                                ? null
                                : () => _use(d['id'] as String, File(path)),
                            trailing: IconButton(
                              tooltip: 'Delete photo from ${clock(at)}',
                              onPressed: () async {
                                if (await confirm(context, 'Delete this photo?', 'It has not been logged.', 'Delete')) {
                                  await _discard(d['id'] as String, path);
                                }
                              },
                              icon: const Icon(Icons.delete_outline),
                            ),
                          );
                        }(),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: _items.isEmpty
          ? null
          : ReviewAction(items: _items, onSave: _busy ? null : _save),
    );
  }
}
