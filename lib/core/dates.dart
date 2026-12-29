const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', //
  'August', 'September', 'October', 'November', 'December',
];
const _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

/// Calendar day in the user's own time, as stored in the database.
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseDay(String key) => DateTime.parse(key);

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Moves by calendar days, so clock changes never skip or repeat a day.
DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

DateTime startOfWeek(DateTime d) => addDays(d, 1 - d.weekday);

String monthName(int m) => _months[m - 1];
String shortMonth(int m) => _months[m - 1].substring(0, 3);
String weekdayName(DateTime d) => _days[d.weekday - 1];
String shortWeekday(DateTime d) => weekdayName(d).substring(0, 3);
String longDate(DateTime d) => '${d.day} ${monthName(d.month)}';
String shortDate(DateTime d) => '${d.day} ${shortMonth(d.month)}';

String clock(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'am' : 'pm'}';
}

/// "20:45" to minutes after midnight.
int minutesOf(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

String hhmm(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
