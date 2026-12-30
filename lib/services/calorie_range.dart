import 'dart:math' as math;

import '../models/food.dart';

/// How the amount was measured, and how far off that usually is.
enum PortionSource {
  weighed(0.02),
  ownUnit(0.06),
  typicalUnit(0.18),
  photo(0.3);

  final double error;
  const PortionSource(this.error);
}

/// Likely lowest and highest calories. An honest range, never a guarantee.
class CalorieRange {
  final double low, high;
  const CalorieRange(this.low, this.high);

  factory CalorieRange.of(double kcal, double foodError, PortionSource portion) {
    // The two errors are independent, so they add as squares.
    final e = math.sqrt(foodError * foodError + portion.error * portion.error);
    return CalorieRange(kcal * (1 - e), kcal * (1 + e));
  }

  factory CalorieRange.forFood(Food f, double kcal, PortionSource portion, Cooking cooking) =>
      // Saying how it was cooked removes part of the doubt.
      CalorieRange.of(kcal, cooking == Cooking.usual ? f.spread : f.spread * 0.8, portion);
}
