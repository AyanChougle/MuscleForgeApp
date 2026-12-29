import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/dates.dart';
import '../core/format.dart';
import '../models/food_log.dart';
import '../theme/app_theme.dart';

/// Bars per day on a dark panel. Unlogged days say so instead of showing 0.
class DayBars extends StatelessWidget {
  final List<DaySummary> days;
  final double Function(DaySummary) value;
  final double target;
  final String unit;
  final ValueChanged<DateTime> onOpen;
  const DayBars({
    super.key,
    required this.days,
    required this.value,
    required this.target,
    required this.unit,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    const h = 140.0;
    final top = math.max(target, days.map(value).fold(0.0, math.max)) * 1.1;
    final wide = days.length <= 10;
    Widget bar(DaySummary d) {
      final v = value(d);
      final label = '${weekdayName(d.day)} ${longDate(d.day)}, ${switch (d.state) {
        DayState.none => 'not logged',
        DayState.partial => '${whole(v)} $unit, partly logged',
        DayState.complete => '${whole(v)} $unit',
      }}';
      final height = math.max(3.0, v / top * h);
      return Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          onTap: () => onOpen(d.day),
          child: SizedBox(
            width: wide ? null : 28,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(
                  height: h,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: switch (d.state) {
                      DayState.none => const FittedBox(
                        child: Text('None', style: TextStyle(fontSize: 11, color: AppTheme.onPanelMuted)),
                      ),
                      DayState.partial => DashedBar(height: height),
                      DayState.complete => Container(
                        height: height,
                        decoration: BoxDecoration(
                          color: AppTheme.lime,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    },
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  child: Text(
                    wide ? shortWeekday(d.day) : '${d.day.day}',
                    style: const TextStyle(fontSize: 12, color: AppTheme.onPanelMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final bars = Stack(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
          spacing: 6,
          children: [for (final d in days) wide ? Expanded(child: bar(d)) : bar(d)],
        ),
        Positioned(
          left: 0,
          right: 0,
          top: h - target / top * h,
          child: const IgnorePointer(
            child: SizedBox(height: 1, child: ColoredBox(color: Colors.white70)),
          ),
        ),
      ],
    );
    return wide ? bars : SingleChildScrollView(scrollDirection: Axis.horizontal, reverse: true, child: bars);
  }
}

class DashedBar extends StatelessWidget {
  final double height;
  const DashedBar({super.key, required this.height});

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      border: Border.all(color: AppTheme.lime),
      borderRadius: BorderRadius.circular(4),
    ),
  );
}

/// Simple line over real dates, so uneven gaps look uneven.
class DateLine extends StatelessWidget {
  final List<(DateTime, double)> points;
  final String semantics;
  const DateLine({super.key, required this.points, required this.semantics});

  @override
  Widget build(BuildContext context) => Semantics(
    label: semantics,
    child: SizedBox(
      height: 130,
      width: double.infinity,
      child: CustomPaint(painter: _LinePainter(points)),
    ),
  );
}

class _LinePainter extends CustomPainter {
  final List<(DateTime, double)> points;
  const _LinePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final lo = points.map((p) => p.$2).reduce(math.min), hi = points.map((p) => p.$2).reduce(math.max);
    final pad = math.max(0.5, (hi - lo) * 0.15);
    final t0 = points.first.$1.millisecondsSinceEpoch;
    final span = points.last.$1.millisecondsSinceEpoch - t0;
    Offset at((DateTime, double) p) => Offset(
      span == 0 ? size.width / 2 : 8 + (p.$1.millisecondsSinceEpoch - t0) / span * (size.width - 16),
      size.height - (p.$2 - lo + pad) / (hi - lo + 2 * pad) * size.height,
    );
    final grid = Paint()..color = AppTheme.emptyTrack;
    for (var i = 0; i <= 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final o = points.map(at).toList();
    canvas.drawPath(
      Path()..addPolygon(o, false),
      Paint()
        ..color = AppTheme.lime
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    final dot = Paint()..color = AppTheme.lime;
    for (final (i, p) in o.indexed) {
      canvas.drawCircle(p, i == o.length - 1 ? 6 : 3, dot);
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.points != points;
}
