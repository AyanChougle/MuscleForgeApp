import 'package:sqflite/sqflite.dart';

import '../../models/food.dart';

enum FoodFilter { all, favourites, mine, recipes }

class FoodRepository {
  final Database _db;
  final void Function() _changed;
  FoodRepository(this._db, this._changed);

  Future<List<Food>> search({
    String query = '',
    String? category,
    FoodFilter filter = FoodFilter.all,
    Set<String> hiddenCategories = const {},
    int limit = 100,
  }) async {
    final where = ['archived_at IS NULL'];
    final args = <Object?>[];
    for (final word in query.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty)) {
      where.add(r"name LIKE ? ESCAPE '\'");
      args.add('%${word.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}')}%');
    }
    if (category != null) {
      where.add('category = ?');
      args.add(category);
    }
    if (hiddenCategories.isNotEmpty) {
      where.add('category NOT IN (${List.filled(hiddenCategories.length, '?').join(',')})');
      args.addAll(hiddenCategories);
    }
    switch (filter) {
      case FoodFilter.all:
        break;
      case FoodFilter.favourites:
        where.add('is_favourite = 1');
      case FoodFilter.mine:
        where.add("source = 'user'");
      case FoodFilter.recipes:
        where.add("source = 'recipe'");
    }
    final rows = await _db.query(
      'foods',
      where: where.join(' AND '),
      whereArgs: args,
      orderBy: 'is_favourite DESC, name COLLATE NOCASE',
      limit: limit,
    );
    return rows.map(Food.fromRow).toList();
  }

  Future<Food?> byId(int id) async {
    final r = await _db.query('foods', where: 'id = ?', whereArgs: [id]);
    return r.isEmpty ? null : Food.fromRow(r.first);
  }

  Future<List<ServingUnit>> units(int foodId) async {
    final r = await _db.query(
      'serving_units',
      where: 'food_id = ?',
      whereArgs: [foodId],
      orderBy: 'id',
    );
    return [
      for (final u in r) ServingUnit(u['label'] as String, (u['grams'] as num).toDouble()),
    ];
  }

  Future<void> saveUnit(int foodId, ServingUnit u) async {
    await _db.insert('serving_units', {
      'food_id': foodId,
      'label': u.label,
      'grams': u.grams,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _changed();
  }

  Future<void> setFavourite(int id, bool on) async {
    await _db.update('foods', {'is_favourite': on ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
    _changed();
  }

  /// Creates or updates a food the user owns.
  Future<int> saveCustom(Food f) async {
    final id = f.id;
    if (id == null) {
      final newId = await _db.insert('foods', f.toRow());
      _changed();
      return newId;
    }
    await _db.update('foods', f.toRow(), where: 'id = ?', whereArgs: [id]);
    _changed();
    return id;
  }

  /// Hides a food from search. Recipes that use it keep working.
  Future<void> archive(int id) async {
    await _db.update(
      'foods',
      {'archived_at': DateTime.now().toUtc().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
    _changed();
  }

  Future<void> unarchive(int id) async {
    await _db.update('foods', {'archived_at': null}, where: 'id = ?', whereArgs: [id]);
    _changed();
  }

  Future<Recipe?> recipe(int id) async {
    final r = await _db.query('recipes', where: 'id = ?', whereArgs: [id]);
    if (r.isEmpty) return null;
    final ing = await _db.rawQuery(
      'SELECT f.*, i.quantity_grams FROM recipe_ingredients i '
      'JOIN foods f ON f.id = i.food_id WHERE i.recipe_id = ? ORDER BY i.id',
      [id],
    );
    return Recipe(
      id: id,
      name: r.first['name'] as String,
      cookedWeight: (r.first['total_weight'] as num).toDouble(),
      servings: (r.first['servings'] as num).toDouble(),
      ingredients: [
        for (final i in ing)
          RecipeIngredient(Food.fromRow(i), (i['quantity_grams'] as num).toDouble()),
      ],
    );
  }

  /// Saves the recipe, its ingredients and its searchable food together.
  /// If any part fails, nothing is saved.
  Future<int> saveRecipe(Recipe r) async {
    final id = await _db.transaction((tx) async {
      final row = {
        'name': r.name,
        'total_weight': r.cookedWeight,
        'servings': r.servings,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };
      final int rid;
      if (r.id == null) {
        rid = await tx.insert('recipes', row);
      } else {
        rid = r.id!;
        await tx.update('recipes', row, where: 'id = ?', whereArgs: [rid]);
        await tx.delete('recipe_ingredients', where: 'recipe_id = ?', whereArgs: [rid]);
      }
      for (final i in r.ingredients) {
        await tx.insert('recipe_ingredients', {
          'recipe_id': rid,
          'food_id': i.food.id,
          'quantity_grams': i.grams,
        });
      }
      final food = Food(
        name: r.name,
        category: 'Regional dishes',
        per100g: r.per100g,
        source: 'recipe',
      ).toRow()..remove('is_favourite');
      final existing = await tx.query(
        'foods',
        columns: ['id'],
        where: "source = 'recipe' AND source_ref = ?",
        whereArgs: ['$rid'],
      );
      final int foodId;
      if (existing.isEmpty) {
        foodId = await tx.insert('foods', {...food, 'source_ref': '$rid'});
      } else {
        foodId = existing.first['id'] as int;
        await tx.update('foods', food, where: 'id = ?', whereArgs: [foodId]);
      }
      await tx.insert('serving_units', {
        'food_id': foodId,
        'label': 'serving',
        'grams': r.servingGrams,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      return foodId;
    });
    _changed();
    return id;
  }
}
