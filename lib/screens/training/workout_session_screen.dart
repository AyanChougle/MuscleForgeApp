import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ids.dart';
import '../../data/exercise_data.dart';
import '../../data/repositories/repos.dart';
import '../../models/exercise.dart';
import '../../models/workout.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../exercise_detail_screen.dart';

class WorkoutSessionScreen extends StatefulWidget {
  final WorkoutSession session;
  const WorkoutSessionScreen({super.key, required this.session});

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  final _clientId = newId();
  late final List<Exercise> _exercises = [
    for (final id in widget.session.exerciseIds) exerciseMap[id]!,
  ];
  late final _done = List.filled(_exercises.length, 0);

  // Clock times rather than tick counts, so locking the phone loses nothing.
  DateTime? _started, _restUntil;
  Timer? _ticker;
  bool _saving = false, _saved = false;

  int get _sets => _done.fold(0, (a, b) => a + b);
  int get _total => _exercises.fold(0, (a, e) => a + _setsOf(e));
  int _setsOf(Exercise e) => widget.session.sets ?? e.sets ?? 3;
  Duration get _elapsed => _started == null ? Duration.zero : DateTime.now().difference(_started!);
  int get _rest {
    final r = _restUntil;
    if (r == null) return 0;
    final ms = r.difference(DateTime.now()).inMilliseconds;
    return ms <= 0 ? 0 : (ms / 1000).ceil();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _start() {
    if (_started != null) return;
    _started = DateTime.now();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    setState(() {});
  }

  void _tapSet(int exercise, int set) {
    _start();
    final e = _exercises[exercise];
    setState(() {
      if (set < _done[exercise]) {
        _done[exercise] = set;
      } else {
        _done[exercise] = set + 1;
        if (_sets < _total) _restUntil = DateTime.now().add(Duration(seconds: e.restSeconds));
      }
    });
  }

  Future<void> _finish() async {
    if (_saving || _saved) return;
    if (_sets < _total) {
      final ok = await confirm(
        context,
        'Finish now?',
        '$_sets of $_total sets are done. The workout will be saved as it is.',
        'Finish',
      );
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    final minutes = (_elapsed.inSeconds / 60).ceil();
    final ok = await guard(
      context,
      () => context.read<Repos>().workouts.add(
        CompletedWorkout(
          clientId: _clientId,
          sessionId: widget.session.id,
          week: widget.session.week,
          completedAt: DateTime.now(),
          durationMinutes: minutes,
          setsCompleted: _sets,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = ok;
    });
    if (!ok) return;
    _ticker?.cancel();
    toast(context, 'Workout saved: $minutes min, $_sets sets');
    Navigator.pop(context);
  }

  static String _clock(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final running = _started != null;
    return PopScope(
      canPop: !running || _saved,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await confirm(
          context,
          'Leave this workout?',
          'Your sets so far will not be saved.',
          'Leave',
        );
        if (leave && context.mounted) {
          setState(() => _saved = true);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) Navigator.pop(context);
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(widget.session.name)),
        body: PageBody(
          children: [
            Panel(
              children: [
                Reading(
                  label: running ? 'Elapsed' : widget.session.focus,
                  value: running ? _clock(_elapsed.inSeconds) : 'Ready',
                  size: 52,
                  right: running && _rest > 0 ? 'Rest ${_clock(_rest)}' : null,
                  rightMuted: running ? null : 'About ${widget.session.estimatedMinutes} min',
                ),
                Semantics(
                  label: '$_sets of $_total sets done',
                  child: Row(
                    spacing: 3,
                    children: [
                      for (var i = 0; i < _total; i++)
                        Expanded(
                          child: Container(
                            height: 14,
                            decoration: BoxDecoration(
                              color: i < _sets ? AppTheme.lime : AppTheme.emptyTrack,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Note('$_sets of $_total sets done', color: AppTheme.onPanelMuted),
                if (_rest > 0)
                  OutlinedButton(
                    onPressed: () => setState(() => _restUntil = null),
                    child: const Text('Skip rest'),
                  ),
              ],
            ),
            for (final (i, e) in _exercises.indexed) _exercise(i, e),
            const Note(
              'Rest between sets, and leave a day or two before training the same muscles again. '
              'Stop if something hurts.',
            ),
          ],
        ),
        bottomNavigationBar: BottomAction(
          child: running
              ? ElevatedButton(
                  onPressed: _saving || _saved || _sets == 0 ? null : _finish,
                  child: const Text('Finish workout'),
                )
              : FilledButton(onPressed: _start, child: const Text('Start workout')),
        ),
      ),
    );
  }

  Widget _exercise(int i, Exercise e) => AppCard(
    children: [
      Row(
        spacing: 8,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                Note('${_setsOf(e)} sets of ${e.reps}, rest ${e.restSeconds} s'),
              ],
            ),
          ),
          TextButton(
            onPressed: () => open<void>(context, ExerciseDetailScreen(exercise: e)),
            child: const Text('How to'),
          ),
        ],
      ),
      Row(
        spacing: 8,
        children: [
          for (var s = 0; s < _setsOf(e); s++)
            Expanded(
              child: Semantics(
                button: true,
                checked: s < _done[i],
                label: '${e.name}, set ${s + 1}',
                excludeSemantics: true,
                child: Material(
                  color: s < _done[i] ? AppTheme.lime : AppTheme.card,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: s < _done[i] ? AppTheme.lime : AppTheme.outline),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _tapSet(i, s),
                    child: SizedBox(
                      height: 48,
                      child: Center(
                        child: s < _done[i]
                            ? const Icon(Icons.check)
                            : Text('${s + 1}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ],
  );
}
