import '../core/dates.dart';
import '../core/format.dart';
import '../services/nutrition_service.dart';
import 'food.dart';

enum MealType {
  breakfast('Breakfast'),
  lunch('Lunch'),
  snack('Evening snack'),
  dinner('Dinner');

  final String label;
  const MealType(this.label);
  static MealType of(String k) => values.firstWhere((m) => m.name == k);

  static MealType forTime(DateTime t) => switch (t.hour) {
    < 11 => breakfast,
    < 16 => lunch,
    < 19 => snack,
    _ => dinner,
  };
}

enum InputMethod { manual, voice, photo, copy }

enum EstimationStatus {
  sourced('sourced'),
  userEntered('user_entered'),
  estimateConfirmed('estimate_confirmed');

  final String key;
  const EstimationStatus(this.key);
  static EstimationStatus of(String k) => values.firstWhere((e) => e.key == k);
}

/// One eaten item. Nutrients are copied in, so editing a food later never
/// changes history.
class FoodLog {
  final int? id;
  final String clientId;
  final int? foodId;
  final String name, unit;
  final double quantity;
  final double? grams, confidence;
  final Nutrients nutrients;
  final MealType meal;
  final DateTime day, loggedAt;
  final InputMethod method;
  final EstimationStatus status;

  /// Likely calorie range; null for entries saved before ranges existed.
  final double? caloriesLow, caloriesHigh;
  final Cooking cooking;

  const FoodLog({
    this.id,
    required this.clientId,
    this.foodId,
    required this.name,
    required this.quantity,
    required this.unit,
    this.grams,
    required this.nutrients,
    required this.meal,
    required this.day,
    required this.loggedAt,
    this.method = InputMethod.manual,
    this.status = EstimationStatus.sourced,
    this.confidence,
    this.caloriesLow,
    this.caloriesHigh,
    this.cooking = Cooking.usual,
  });

  factory FoodLog.fromRow(Map<String, Object?> r) => FoodLog(
    id: r['id'] as int,
    clientId: r['client_id'] as String,
    foodId: r['food_id'] as int?,
    name: r['food_name_snapshot'] as String,
    quantity: (r['quantity'] as num).toDouble(),
    unit: r['unit'] as String,
    grams: (r['grams'] as num?)?.toDouble(),
    nutrients: Nutrients(
      (r['calories'] as num).toDouble(),
      (r['protein'] as num).toDouble(),
      (r['carbs'] as num).toDouble(),
      (r['fat'] as num).toDouble(),
    ),
    meal: MealType.of(r['meal_type'] as String),
    day: parseDay(r['local_date'] as String),
    loggedAt: DateTime.parse(r['logged_at'] as String).toLocal(),
    method: InputMethod.values.byName(r['input_method'] as String),
    status: EstimationStatus.of(r['estimation_status'] as String),
    confidence: (r['confidence'] as num?)?.toDouble(),
    caloriesLow: (r['calories_low'] as num?)?.toDouble(),
    caloriesHigh: (r['calories_high'] as num?)?.toDouble(),
    cooking: Cooking.of(r['cooking'] as String?),
  );

  /// The same food again, for repeating or copying a meal.
  FoodLog again({
    required String clientId,
    required MealType meal,
    required DateTime day,
    InputMethod method = InputMethod.manual,
  }) => FoodLog(
    clientId: clientId,
    foodId: foodId,
    name: name,
    quantity: quantity,
    unit: unit,
    grams: grams,
    nutrients: nutrients,
    meal: meal,
    day: day,
    loggedAt: DateTime.now(),
    method: method,
    status: status,
    confidence: confidence,
    caloriesLow: caloriesLow,
    caloriesHigh: caloriesHigh,
    cooking: cooking,
  );

  Map<String, Object?> toRow() => {
    'client_id': clientId,
    'user_id': 1,
    'food_id': foodId,
    'food_name_snapshot': name,
    'quantity': quantity,
    'unit': unit,
    'grams': grams,
    'calories': nutrients.calories,
    'protein': nutrients.protein,
    'carbs': nutrients.carbs,
    'fat': nutrients.fat,
    'meal_type': meal.name,
    'local_date': dayKey(day),
    'logged_at': loggedAt.toUtc().toIso8601String(),
    'input_method': method.name,
    'estimation_status': status.key,
    'confidence': confidence,
    'calories_low': caloriesLow,
    'calories_high': caloriesHigh,
    'cooking': cooking.key,
  };

  String get portion => portionText(quantity, unit, grams);

  bool get isEstimate => status == EstimationStatus.estimateConfirmed;
}

enum DayState { none, partial, complete }

class DaySummary {
  final DateTime day;
  final Nutrients total;
  final DayState state;
  const DaySummary(this.day, this.total, this.state);
}
