import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/repositories/repos.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Loads data and reloads it whenever something is saved. Shows loading,
/// error and content states, and keeps old content visible while reloading.
class DataView<T> extends StatefulWidget {
  final Future<T> Function(Repos) load;
  final Widget Function(BuildContext, T) builder;

  /// Reload when this changes, for example the selected day.
  final Object? deps;
  const DataView({super.key, required this.load, required this.builder, this.deps});

  @override
  State<DataView<T>> createState() => _DataViewState<T>();
}

class _DataViewState<T> extends State<DataView<T>> {
  T? _data;
  bool _loaded = false;
  Object? _error;
  int _request = 0;
  int? _revision;
  late Repos _repos;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _repos = context.watch<Repos>();
    if (_revision != _repos.revision) _load();
  }

  @override
  void didUpdateWidget(DataView<T> old) {
    super.didUpdateWidget(old);
    if (old.deps != widget.deps) _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    _revision = _repos.revision;
    try {
      final d = await widget.load(_repos);
      if (!mounted || request != _request) return;
      setState(() {
        _data = d;
        _loaded = true;
        _error = null;
      });
    } catch (e, s) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: s));
      if (mounted && request == _request) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: ErrorCard(
          title: 'This could not be loaded',
          message: 'Nothing has been deleted. Try again, or restart the app if this keeps happening.',
          onRetry: () {
            setState(() => _error = null);
            _load();
          },
        ),
      );
    }
    if (!_loaded) return const LoadingBlocks();
    return widget.builder(context, _data as T);
  }
}

class LoadingBlocks extends StatelessWidget {
  const LoadingBlocks({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 16,
        children: [
          for (final h in const [150.0, 96.0, 180.0])
            Container(
              height: h,
              decoration: BoxDecoration(
                color: AppTheme.divider,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
        ],
      ),
    ),
  );
}
