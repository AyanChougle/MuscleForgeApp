import '../models/food.dart';

/// Finds foods by name, other names, and near spellings such as "birayni" or
/// "pulav". Exact matches always come before near ones.
List<Food> searchFoods(String query, List<Food> foods) {
  final words = _words(query);
  if (words.isEmpty) return query.trim().isEmpty ? foods : const [];
  final scored = <(int, int, Food)>[];
  var bestHits = 0;
  for (final (i, f) in foods.indexed) {
    final name = _words(f.name), other = _words(f.aka);
    var score = 0, hits = 0;
    for (final w in words) {
      final s = _score(w, name, other);
      if (s != null) {
        hits++;
        score += s;
      }
    }
    if (hits == 0) continue;
    if (hits > bestHits) bestHits = hits;
    // Whole-name matches first, then favourites, then shorter names.
    if (name.join(' ') == words.join(' ')) score -= 10;
    scored.add((hits, score * 1000 + name.length * 100 - (f.favourite ? 500 : 0) + (i > 99 ? 99 : i), f));
  }
  // Keep only foods that match as many words as the best one does.
  final best = scored.where((s) => s.$1 == bestHits).toList();
  // When something matches every word properly, leave near spellings out.
  final clean = best.where((s) => s.$2 < _near * 1000).toList();
  final out = clean.isEmpty || bestHits < words.length ? best : clean;
  out.sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final s in out) s.$3];
}

const _near = 20;

List<String> _words(String s) => s
    .toLowerCase()
    .split(RegExp(r"[^a-z0-9\u0900-\u097f]+"))
    .where((w) => w.isNotEmpty)
    .toList();

int? _score(String w, List<String> name, List<String> other) {
  if (name.contains(w)) return 0;
  if (other.contains(w)) return 1;
  if (name.any((n) => n.startsWith(w))) return 2;
  if (other.any((n) => n.startsWith(w))) return 3;
  if (w.length >= 3 && [...name, ...other].any((n) => n.contains(w))) return 4;
  if (w.length < 4) return null;
  final allowed = w.length <= 5 ? 1 : 2;
  final near = [...name, ...other].any(
    (n) => n.length >= 4 && n[0] == w[0] && editDistance(w, n) <= allowed,
  );
  return near ? _near : null;
}

/// Letters to add, remove, change or swap to turn [a] into [b].
int editDistance(String a, String b) {
  final d = List.generate(a.length + 1, (i) => List.filled(b.length + 1, 0)..[0] = i);
  for (var j = 0; j <= b.length; j++) {
    d[0][j] = j;
  }
  for (var i = 1; i <= a.length; i++) {
    for (var j = 1; j <= b.length; j++) {
      final same = a[i - 1] == b[j - 1];
      var v = d[i - 1][j - 1] + (same ? 0 : 1);
      if (d[i - 1][j] + 1 < v) v = d[i - 1][j] + 1;
      if (d[i][j - 1] + 1 < v) v = d[i][j - 1] + 1;
      if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1] && d[i - 2][j - 2] + 1 < v) {
        v = d[i - 2][j - 2] + 1;
      }
      d[i][j] = v;
    }
  }
  return d[a.length][b.length];
}
