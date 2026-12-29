/// 1615.4 to "1,615".
String whole(num v) {
  final s = v.round().abs().toString();
  final b = StringBuffer(v.round() < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

/// Up to one decimal, without a trailing ".0".
String trim1(num v) {
  final s = v.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

/// Accepts "72.5" and "72,5".
double? parseNumber(String s) {
  final v = double.tryParse(s.trim().replaceAll(',', '.'));
  return v == null || !v.isFinite ? null : v;
}

/// "1 piece", "2 pieces". Grams and millilitres never change.
String portionText(double quantity, String unit, double? grams) {
  final direct = unit == 'g' || unit == 'ml';
  final u = direct || quantity <= 1 ? unit : (unit.endsWith('ss') ? '${unit}es' : '${unit}s');
  return '${trim1(quantity)} $u${direct || grams == null ? '' : ', ${whole(grams)} g'}';
}
