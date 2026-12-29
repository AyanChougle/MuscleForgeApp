import '../core/dates.dart';
import '../models/food_log.dart';
import '../models/profile.dart';

class PlannedReminder {
  final int id;
  final DateTime at;
  final String title, body;
  const PlannedReminder(this.id, this.at, this.title, this.body);
}

const reminderTypes = ['breakfast', 'lunch', 'snack', 'dinner', 'protein'];
const reminderDays = 7;

/// Fixed per type and day of the month, so rescheduling replaces a reminder.
int reminderId(String type, DateTime day) => (reminderTypes.indexOf(type) + 1) * 100 + day.day;

/// True inside quiet hours, including ranges that cross midnight.
bool inQuietHours(int minute, int start, int end) => start == end
    ? false
    : start < end
    ? minute >= start && minute < end
    : minute >= start || minute < end;

/// Decides every reminder for the next week. No platform code, so it is
/// fully testable.
List<PlannedReminder> planReminders({
  required DateTime now,
  required bool enabled,
  required Map<String, ReminderSetting> settings,
  required String quietStart,
  required String quietEnd,
  required Set<MealType> loggedToday,
  required double proteinRemaining,
}) {
  if (!enabled) return const [];
  final qs = minutesOf(quietStart), qe = minutesOf(quietEnd);
  final out = <PlannedReminder>[];
  for (var i = 0; i < reminderDays; i++) {
    final day = addDays(now, i);
    final today = i == 0;
    for (final type in reminderTypes) {
      final s = settings[type];
      if (s == null || !s.enabled) continue;
      final m = minutesOf(s.time);
      final at = DateTime(day.year, day.month, day.day, m ~/ 60, m % 60);
      if (!at.isAfter(now) || inQuietHours(m, qs, qe)) continue;
      if (type == 'protein') {
        final left = proteinRemaining.ceil();
        if (today && left <= 0) continue;
        out.add(
          today
              ? PlannedReminder(
                  reminderId(type, day),
                  at,
                  '$left g of protein to go',
                  'Log your next meal to update your progress.',
                )
              : PlannedReminder(
                  reminderId(type, day),
                  at,
                  'Check your protein for today',
                  'Open MuscleForge to see what is left.',
                ),
        );
      } else {
        final meal = MealType.of(type);
        if (today && loggedToday.contains(meal)) continue;
        out.add(
          PlannedReminder(
            reminderId(type, day),
            at,
            'Time to log ${meal == MealType.snack ? 'your snack' : type}',
            'Add what you ate while you remember it.',
          ),
        );
      }
    }
  }
  return out;
}
