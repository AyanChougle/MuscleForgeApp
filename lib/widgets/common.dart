import 'package:flutter/material.dart';

import '../core/format.dart';
import '../theme/app_theme.dart';

const _small = TextStyle(fontSize: 13, color: AppTheme.textSecondary);

/// Page body: scrolls, and stays readable on wide screens.
class PageBody extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  const PageBody({super.key, required this.children, this.spacing = 16});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing,
          children: children,
        ),
      ),
    ),
  );
}

/// Pinned action at the bottom of a page.
class BottomAction extends StatelessWidget {
  final Widget child;
  final String? note;
  const BottomAction({super.key, required this.child, this.note});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppTheme.card,
      border: Border(top: BorderSide(color: AppTheme.divider)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [child, if (note != null) Text(note!, style: _small)],
        ),
      ),
    ),
  );
}

class AppCard extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  const AppCard({
    super.key,
    required this.children,
    this.spacing = 10,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing,
          children: children,
        ),
      ),
    ),
  );
}

/// Dark instrument panel.
class Panel extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final VoidCallback? onTap;
  const Panel({super.key, required this.children, this.spacing = 12, this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: AppTheme.panel,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: AppTheme.onPanel),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: spacing,
            children: children,
          ),
        ),
      ),
    ),
  );
}

/// Rows separated by thin lines.
class RowCard extends StatelessWidget {
  final List<Widget> children;
  const RowCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in children.indexed) ...[
          if (i > 0) const Divider(height: 1, indent: 14, endIndent: 14, color: AppTheme.divider),
          c,
        ],
      ],
    ),
  );
}

class InfoRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading, trailing;
  final VoidCallback? onTap;
  const InfoRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final end = trailing ?? (onTap == null ? null : const Icon(Icons.chevron_right));
    // With large text, amounts and buttons move below the words.
    final stack = trailing != null && trailing is! Switch && largeText(context);
    final row = Row(
      spacing: 12,
      children: [
        ?leading,
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              if (subtitle != null) Text(subtitle!, style: _small),
            ],
          ),
        ),
        if (!stack) ?end,
      ],
    );
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: stack
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    row,
                    Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(fit: BoxFit.scaleDown, child: end),
                    ),
                  ],
                )
              : row,
        ),
      ),
    );
  }
}

bool largeText(BuildContext context) => MediaQuery.textScalerOf(context).scale(10) > 13;

class SectionTitle extends StatelessWidget {
  final String title;
  final String? note;
  final Widget? action;
  const SectionTitle(this.title, {super.key, this.note, this.action});

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
      if (note != null || action != null)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (note != null) Flexible(child: Text(note!, style: _small)),
            ?action,
          ],
        ),
    ],
  );
}

class Note extends StatelessWidget {
  final String text;
  final Color color;
  const Note(this.text, {super.key, this.color = AppTheme.textSecondary});

  @override
  Widget build(BuildContext context) => Text(text, style: _small.copyWith(color: color));
}

/// "425 kcal"
class Amount extends StatelessWidget {
  final num value;
  final String unit;
  final bool approximate;
  const Amount(this.value, {super.key, this.unit = 'kcal', this.approximate = false});

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: '${approximate ? '~' : ''}${whole(value)}',
      style: const TextStyle(fontWeight: FontWeight.w600),
      children: [
        TextSpan(text: ' $unit', style: _small.copyWith(fontWeight: FontWeight.w500)),
      ],
    ),
  );
}

/// Large reading for a panel, with two small lines on the right.
class Reading extends StatelessWidget {
  final String label, value, unit;
  final String? right, rightMuted;
  final double size;
  const Reading({
    super.key,
    required this.label,
    required this.value,
    this.unit = '',
    this.right,
    this.rightMuted,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    const muted = TextStyle(fontSize: 13, color: AppTheme.onPanelMuted);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      runSpacing: 8,
      spacing: 16,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: muted),
            Text.rich(
              TextSpan(
                text: value,
                style: barlow(
                  fontSize: size,
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                  color: AppTheme.onPanel,
                ),
                children: [
                  if (unit.isNotEmpty)
                    TextSpan(text: ' $unit', style: barlow(fontSize: 16, color: AppTheme.onPanelMuted)),
                ],
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (right != null) Text(right!, style: const TextStyle(fontSize: 14)),
            if (rightMuted != null) Text(rightMuted!, style: muted),
          ],
        ),
      ],
    );
  }
}

/// Lime on a dark track, because lime on white cannot be seen.
class InstrumentBar extends StatelessWidget {
  final double value;
  final double height;
  const InstrumentBar(this.value, {super.key, this.height = 10});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      height: height,
      padding: const EdgeInsets.all(2),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: AppTheme.panel,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: FractionallySizedBox(
        widthFactor: value.isFinite ? value.clamp(0.0, 1.0) : 0,
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTheme.lime,
            borderRadius: BorderRadius.circular(height / 2),
          ),
        ),
      ),
    ),
  );
}

/// One segment per meal, sized by its calories. Anything past the target is
/// a white segment.
class DayGauge extends StatelessWidget {
  final List<(String, double)> meals;
  final double target;
  const DayGauge({super.key, required this.meals, required this.target});

  @override
  Widget build(BuildContext context) {
    final segments = <(double, Color)>[];
    var sum = 0.0, over = 0.0;
    for (final (_, k) in meals) {
      if (k <= 0) continue;
      final inside = (target - sum).clamp(0.0, k);
      if (inside > 0) segments.add((inside, AppTheme.lime));
      over += k - inside;
      sum += k;
    }
    if (over > 0) segments.add((over, Colors.white));
    if (sum < target) segments.add((target - sum, AppTheme.emptyTrack));
    final words = [
      for (final (n, k) in meals)
        if (k > 0) '$n ${whole(k)}',
    ].join(', ');
    return Semantics(
      label: '${whole(sum)} of ${whole(target)} kilocalories eaten${words.isEmpty ? '' : ': $words'}',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: 20,
          child: Row(
            spacing: 3,
            children: [
              for (final (v, c) in segments)
                Expanded(
                  flex: (v * 10).round().clamp(1, 1 << 30),
                  child: ColoredBox(color: c, child: const SizedBox.expand()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class Choice<T> {
  final T value;
  final String label;
  const Choice(this.value, this.label);
}

/// Single choice shown as wrapping pills.
class ChoicePills<T> extends StatelessWidget {
  final List<Choice<T>> choices;
  final T? selected;
  final ValueChanged<T> onChanged;
  const ChoicePills({
    super.key,
    required this.choices,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final c in choices)
        Semantics(
          button: true,
          selected: c.value == selected,
          child: Material(
            color: c.value == selected ? AppTheme.textPrimary : AppTheme.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: c.value == selected ? AppTheme.textPrimary : AppTheme.outline,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onChanged(c.value),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                  child: Text(
                    c.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: c.value == selected ? Colors.white : AppTheme.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// Equal-width tabs inside a page.
class Segments<T> extends StatelessWidget {
  final List<Choice<T>> choices;
  final T selected;
  final ValueChanged<T> onChanged;
  const Segments({
    super.key,
    required this.choices,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppTheme.divider,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      spacing: 4,
      children: [
        for (final c in choices)
          Expanded(
            child: Semantics(
              button: true,
              selected: c.value == selected,
              child: Material(
                color: c.value == selected ? AppTheme.textPrimary : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onChanged(c.value),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: Alignment.center,
                    child: Text(
                      c.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: c.value == selected ? Colors.white : AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Solid outline means the user's own data; dashed means an estimate.
class StatusTag extends StatelessWidget {
  final String label;
  final bool dashed;
  const StatusTag(this.label, {super.key, this.dashed = false});

  @override
  Widget build(BuildContext context) => DashedBox(
    dashed: dashed,
    radius: 6,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
    ),
  );
}

class DashedBox extends StatelessWidget {
  final Widget child;
  final bool dashed;
  final double radius;
  final Color color;
  const DashedBox({
    super.key,
    required this.child,
    this.dashed = true,
    this.radius = 16,
    this.color = AppTheme.textPrimary,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _BorderPainter(dashed, radius, color),
    child: child,
  );
}

class _BorderPainter extends CustomPainter {
  final bool dashed;
  final double radius;
  final Color color;
  const _BorderPainter(this.dashed, this.radius, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = color;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(0.5), Radius.circular(radius)));
    if (!dashed) {
      canvas.drawPath(path, paint);
      return;
    }
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 7) {
        canvas.drawPath(m.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_BorderPainter old) =>
      old.dashed != dashed || old.radius != radius || old.color != color;
}

class ErrorCard extends StatelessWidget {
  final String title, message;
  final VoidCallback onRetry;
  const ErrorCard({super.key, required this.title, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => AppCard(
    spacing: 14,
    padding: const EdgeInsets.all(18),
    children: [
      const Align(
        alignment: Alignment.centerLeft,
        child: Icon(Icons.warning_amber_rounded, color: AppTheme.errorText, size: 32),
      ),
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      Text(message),
      FilledButton(onPressed: onRetry, child: const Text('Try again')),
    ],
  );
}

class EmptyCard extends StatelessWidget {
  final String title, message;
  final String? action;
  final VoidCallback? onAction;
  const EmptyCard({
    super.key,
    required this.title,
    required this.message,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) => AppCard(
    children: [
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      Text(message, style: const TextStyle(color: AppTheme.textSecondary)),
      if (action != null) FilledButton(onPressed: onAction, child: Text(action!)),
    ],
  );
}

void toast(BuildContext context, String message, {String? action, VoidCallback? onAction}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 6),
        persist: false,
        action: action == null ? null : SnackBarAction(label: action, onPressed: onAction!),
      ),
    );
}

/// Runs a save and explains a failure in plain words. Returns true on success.
Future<bool> guard(BuildContext context, Future<void> Function() save) async {
  try {
    await save();
    return true;
  } catch (e, s) {
    FlutterError.reportError(FlutterErrorDetails(exception: e, stack: s));
    if (context.mounted) toast(context, 'That was not saved. Please try again.');
    return false;
  }
}

Future<bool> confirm(BuildContext context, String title, String message, String action) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(c, true), child: Text(action)),
        ],
      ),
    ) ??
    false;

Future<T?> open<T>(BuildContext context, Widget screen) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => screen));

/// Number field with a label and unit.
class NumberField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? unit;
  final String? Function(double?)? check;
  final ValueChanged<String>? onChanged;
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    this.unit,
    this.check,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label, suffixText: unit, errorMaxLines: 3),
    autovalidateMode: AutovalidateMode.onUserInteraction,
    validator: (v) => check?.call(parseNumber(v ?? '')),
    onChanged: onChanged,
  );
}

String? Function(double?) between(double min, double max, String what) =>
    (v) => v == null || v < min || v > max
    ? 'Enter $what from ${trim1(min)} to ${trim1(max)}.'
    : null;
