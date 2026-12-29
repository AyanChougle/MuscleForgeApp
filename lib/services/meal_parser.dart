import '../models/food.dart';

/// One food heard in a sentence. Anything missing stays missing: the parser
/// never guesses a food, an amount or a serving size.
class ParsedFood {
  final String heard, name;
  final double? quantity;

  /// Canonical unit such as "g", "ml", "bowl" or "piece"; null when not said.
  final String? unit;
  const ParsedFood(this.heard, this.name, this.quantity, this.unit);
}

const _numbers = <String, double>{
  'a': 1, 'an': 1, 'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, 'six': 6, //
  'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10, 'eleven': 11, 'twelve': 12, 'fifteen': 15,
  'twenty': 20, 'thirty': 30, 'forty': 40, 'fifty': 50, 'sixty': 60, 'seventy': 70,
  'eighty': 80, 'ninety': 90, 'half': 0.5, 'quarter': 0.25,
  'ek': 1, 'do': 2, 'teen': 3, 'char': 4, 'chaar': 4, 'paanch': 5, 'panch': 5, 'chhe': 6,
  'saat': 7, 'aath': 8, 'nau': 9, 'das': 10, 'aadha': 0.5, 'adha': 0.5, 'dedh': 1.5,
  'dhai': 2.5, 'sau': 100,
  'एक': 1, 'दो': 2, 'तीन': 3, 'चार': 4, 'पांच': 5, 'पाँच': 5, 'छह': 6, 'सात': 7, 'आठ': 8,
  'नौ': 9, 'दस': 10, 'आधा': 0.5, 'डेढ़': 1.5, 'ढाई': 2.5, 'सौ': 100,
};

const _units = <String, String>{
  'g': 'g', 'gm': 'g', 'gms': 'g', 'gram': 'g', 'grams': 'g', 'ग्राम': 'g', //
  'kg': 'kg', 'kilo': 'kg', 'kilos': 'kg', 'kilogram': 'kg', 'kilograms': 'kg',
  'ml': 'ml', 'millilitre': 'ml', 'millilitres': 'ml', 'milliliters': 'ml',
  'litre': 'l', 'litres': 'l', 'liter': 'l', 'liters': 'l',
  'bowl': 'bowl', 'bowls': 'bowl', 'katori': 'bowl', 'katoris': 'bowl', 'कटोरी': 'bowl',
  'cup': 'cup', 'cups': 'cup', 'glass': 'glass', 'glasses': 'glass', 'गिलास': 'glass',
  'plate': 'plate', 'plates': 'plate', 'piece': 'piece', 'pieces': 'piece', 'pcs': 'piece',
  'slice': 'slice', 'slices': 'slice', 'scoop': 'scoop', 'scoops': 'scoop',
  'spoon': 'tablespoon', 'spoons': 'tablespoon', 'tablespoon': 'tablespoon',
  'tablespoons': 'tablespoon', 'tbsp': 'tablespoon', 'teaspoon': 'teaspoon',
  'teaspoons': 'teaspoon', 'tsp': 'teaspoon',
};

const _synonyms = <String, String>{
  'chapatis': 'chapati', 'chapatti': 'chapati', 'chapattis': 'chapati', 'chappati': 'chapati', //
  'chapathi': 'chapati', 'roti': 'chapati', 'rotis': 'chapati', 'phulka': 'chapati',
  'phulkas': 'chapati', 'रोटी': 'chapati', 'चपाती': 'chapati',
  'daal': 'dal', 'dhal': 'dal', 'lentils': 'dal', 'दाल': 'dal',
  'paneers': 'paneer', 'panir': 'paneer', 'पनीर': 'paneer',
  'chawal': 'rice', 'चावल': 'rice', 'eggs': 'egg', 'anda': 'egg', 'ande': 'egg', 'अंडा': 'egg',
  'अंडे': 'egg', 'dahi': 'curd', 'yoghurt': 'yogurt', 'दही': 'curd', 'doodh': 'milk', 'दूध': 'milk',
  'aloo': 'potato', 'bananas': 'banana', 'kela': 'banana', 'केला': 'banana', 'apples': 'apple',
  'idlis': 'idli', 'dosas': 'dosa', 'parathas': 'paratha', 'samosas': 'samosa',
  'chai': 'tea', 'चाय': 'tea', 'almond': 'almonds', 'badam': 'almonds',
};

const _filler = {
  'of', 'the', 'some', 'i', 'had', 'ate', 'have', 'with', 'my', 'for', 'ka', 'ki', 'ke', //
  'breakfast', 'lunch', 'dinner', 'snack', 'today', 'was', 'were',
};

List<ParsedFood> parseMeal(String text) {
  final clean = text
      .toLowerCase()
      .replaceAllMapped(RegExp(r'(\d)([a-z])'), (m) => '${m[1]} ${m[2]}')
      .replaceAll('½', ' 0.5 ')
      .replaceAll(RegExp(r'[.!?](?!\d)'), ',');
  final parts = clean.split(RegExp(r',(?!\d)|;|\n|\+|&|\s(?:and|plus|aur|और)\s'));
  return [
    for (final p in parts)
      if (_parsePart(p.trim()) case final f?) f,
  ];
}

ParsedFood? _parsePart(String part) {
  if (part.isEmpty) return null;
  double? quantity;
  String? unit;
  final name = <String>[];
  for (final w in part.split(RegExp(r'\s+'))) {
    final n = double.tryParse(w) ?? _numbers[w];
    if (n != null) {
      final q = quantity;
      if (q == null) {
        quantity = n;
      } else if (n == 100 && q < 10) {
        quantity = q * 100; // two hundred, do sau
      } else if (q >= 20 && n < 10 && n >= 1) {
        quantity = q + n; // twenty five
      } else if (n < 1) {
        quantity = q * n; // half a bowl said as "one half"
      }
    } else if (w == 'hundred') {
      quantity = (quantity ?? 1) * 100;
    } else if (unit == null && _units.containsKey(w)) {
      unit = _units[w];
    } else if (!_filler.contains(w)) {
      name.add(_synonyms[w] ?? w);
    }
  }
  if (name.isEmpty) return null;
  if (unit == 'kg' && quantity != null) {
    quantity *= 1000;
    unit = 'g';
  } else if (unit == 'l' && quantity != null) {
    quantity *= 1000;
    unit = 'ml';
  }
  return ParsedFood(part, name.join(' '), quantity, unit);
}

/// Foods that could match [name], best first. More than one means "ask".
List<Food> matchFoods(String name, List<Food> foods) {
  final words = name.split(' ');
  final hits = <(int, Food)>[];
  for (final f in foods) {
    final n = f.name.toLowerCase();
    final nameWords = n.split(RegExp(r'[^a-z\u0900-\u097f]+'));
    if (!words.every(nameWords.contains)) continue;
    final exact = n == name || nameWords.first == words.first && nameWords.length == words.length;
    hits.add(((exact ? 0 : 2) + (f.favourite ? -1 : 0), f));
  }
  hits.sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.name.compareTo(b.$2.name));
  final exact = hits.where((h) => h.$2.name.toLowerCase() == name).toList();
  if (exact.length == 1) return [exact.first.$2];
  return [for (final h in hits) h.$2];
}
