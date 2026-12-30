import '../models/food_log.dart';
import '../models/profile.dart';
import 'nutrition_service.dart';

enum CheckVerdict { needMoreData, onTrack, tooSlow, tooFast }

/// Compares logged calories with the weight trend. The scale includes every
/// spoon of oil that logging missed, so this corrects for steady errors in
/// the log without knowing where they came from.
class CalorieCheck {
  final CheckVerdict verdict;
  final int completeDays, weighIns;
  final double averageIntake, kgPerWeek;

  /// Calories, by the user's own logging, at which weight would hold steady.
  final double balance;

  /// Suggested change to the daily target; 0 when none is needed.
  final double change;

  const CalorieCheck(
    this.verdict, {
    this.completeDays = 0,
    this.weighIns = 0,
    this.averageIntake = 0,
    this.kgPerWeek = 0,
    this.balance = 0,
    this.change = 0,
  });

  static const window = 28, minDays = 14, minWeighIns = 4, minSpan = 14;

  /// Expected change per week as a share of body weight.
  static (double, double)? expected(Goal g) => switch (g) {
    Goal.muscleGain => (0.001, 0.005),
    Goal.maintain => (-0.002, 0.002),
    Goal.fatLoss => (-0.0075, -0.0025),
    Goal.custom => null,
  };

  factory CalorieCheck.of({
    required List<DaySummary> days,
    required List<WeightLog> weights,
    required Goal goal,
    required double target,
  }) {
    final done = days.where((d) => d.state == DayState.complete).toList();
    final from = days.first.day;
    final byDay = <DateTime, double>{
      for (final w in weights.reversed)
        if (!w.day.isBefore(from) && !w.day.isAfter(days.last.day)) w.day: w.kg,
    };
    final xs = byDay.keys.map((d) => d.difference(from).inHours / 24).toList();
    final ys = byDay.values.toList();
    final span = xs.isEmpty
        ? 0.0
        : xs.reduce((a, b) => a > b ? a : b) - xs.reduce((a, b) => a < b ? a : b);
    if (done.length < minDays || xs.length < minWeighIns || span < minSpan) {
      return CalorieCheck(
        CheckVerdict.needMoreData,
        completeDays: done.length,
        weighIns: xs.length,
      );
    }
    final mx = xs.reduce((a, b) => a + b) / xs.length, my = ys.reduce((a, b) => a + b) / ys.length;
    var top = 0.0, bottom = 0.0;
    for (var i = 0; i < xs.length; i++) {
      top += (xs[i] - mx) * (ys[i] - my);
      bottom += (xs[i] - mx) * (xs[i] - mx);
    }
    final perDay = top / bottom;
    final intake = done.fold(0.0, (a, d) => a + d.total.calories) / done.length;
    final share = perDay * 7 / my;
    final range = expected(goal);
    final verdict = range == null || share >= range.$1 && share <= range.$2
        ? CheckVerdict.onTrack
        : goal == Goal.fatLoss
        ? (share > range.$2 ? CheckVerdict.tooSlow : CheckVerdict.tooFast)
        : (share < range.$1 ? CheckVerdict.tooSlow : CheckVerdict.tooFast);
    // One small step at a time, and never below the floor used for targets.
    var change = 0.0;
    if (verdict == CheckVerdict.tooSlow || verdict == CheckVerdict.tooFast) {
      final up = range != null && share < range.$1;
      change = up ? 150 : -150;
      if (!up && target + change < 1500) change = target > 1500 ? 1500 - target : 0;
    }
    return CalorieCheck(
      verdict,
      completeDays: done.length,
      weighIns: xs.length,
      averageIntake: intake,
      kgPerWeek: perDay * 7,
      // About 7,700 kcal per kg of body weight.
      balance: intake - perDay * 7700,
      change: change,
    );
  }

  /// Changes carbohydrates only, so protein stays where the user set it.
  static Nutrients adjust(Nutrients t, double change) {
    final carbs = t.carbs + change / 4;
    return Nutrients(t.calories + change, t.protein, carbs < 0 ? 0 : carbs, t.fat);
  }
}
