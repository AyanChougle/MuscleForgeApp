import 'package:sqflite/sqflite.dart';

/// Starter foods with typical per-100 g values, rounded. They are general
/// approximations for everyday tracking, not taken from a licensed database,
/// and the app labels every one as a typical value.
const seedSource = 'MuscleForge starter set';
const seedVersion = '2026-12';

typedef SeedFood = (
  String name,
  String category,
  double kcal,
  double protein,
  double carbs,
  double fat,
  Map<String, double> units,
);

const seedFoodList = <SeedFood>[
  ('Rice, cooked', 'Rice and grains', 130, 2.7, 28, 0.3, {}),
  ('Brown rice, cooked', 'Rice and grains', 123, 2.7, 25.6, 1, {}),
  ('Chapati', 'Rice and grains', 300, 9.8, 56, 4, {'piece': 40}),
  ('Paratha, plain', 'Rice and grains', 326, 7, 45, 13, {'piece': 70}),
  ('Naan', 'Rice and grains', 290, 9, 50, 6, {'piece': 90}),
  ('Bread, white', 'Rice and grains', 265, 9, 49, 3.2, {'slice': 28}),
  ('Bread, whole wheat', 'Rice and grains', 250, 12, 43, 3.5, {'slice': 30}),
  ('Oats, dry', 'Rice and grains', 380, 13, 67, 7, {}),
  ('Poha, cooked', 'Regional dishes', 138, 2.5, 24, 3.5, {}),
  ('Upma', 'Regional dishes', 130, 3.2, 19, 4.6, {}),
  ('Idli', 'Regional dishes', 135, 4.5, 28, 0.6, {'piece': 40}),
  ('Dosa, plain', 'Regional dishes', 170, 4, 29, 4, {'piece': 85}),
  ('Khichdi', 'Regional dishes', 115, 4, 18, 3, {}),
  ('Biryani, vegetable', 'Regional dishes', 150, 3.5, 23, 5, {}),
  ('Biryani, chicken', 'Regional dishes', 165, 9, 18, 6.2, {}),
  ('Toor dal, cooked', 'Dal and legumes', 110, 6, 16, 2.5, {}),
  ('Moong dal, cooked', 'Dal and legumes', 105, 6.5, 15, 2.2, {}),
  ('Masoor dal, cooked', 'Dal and legumes', 110, 7, 16, 2.2, {}),
  ('Chana dal, cooked', 'Dal and legumes', 130, 7, 19, 3, {}),
  ('Dal makhani', 'Dal and legumes', 140, 6, 14, 6.8, {}),
  ('Rajma, cooked', 'Dal and legumes', 126, 6.5, 18, 3.2, {}),
  ('Chole, cooked', 'Dal and legumes', 145, 6.8, 19, 4.8, {}),
  ('Sambar', 'Dal and legumes', 65, 2.8, 9, 2, {}),
  ('Soya chunks, dry', 'Dal and legumes', 345, 52, 33, 0.5, {}),
  ('Sprouts, moong', 'Dal and legumes', 35, 3.5, 6, 0.2, {}),
  ('Rajma, dry', 'Dal and legumes', 340, 23, 60, 1.2, {}),
  ('Potato, boiled', 'Vegetables', 87, 1.9, 20, 0.1, {}),
  ('Onion', 'Vegetables', 40, 1.1, 9, 0.1, {}),
  ('Tomato', 'Vegetables', 18, 0.9, 3.9, 0.2, {}),
  ('Cucumber', 'Vegetables', 15, 0.7, 3.6, 0.1, {}),
  ('Spinach, cooked', 'Vegetables', 23, 3, 3.8, 0.3, {}),
  ('Mixed vegetable sabzi', 'Vegetables', 95, 2.5, 10, 5, {}),
  ('Aloo gobi', 'Vegetables', 100, 2.4, 12, 5, {}),
  ('Bhindi sabzi', 'Vegetables', 105, 2.2, 9, 6.8, {}),
  ('Banana', 'Fruits', 89, 1.1, 23, 0.3, {'piece': 118}),
  ('Apple', 'Fruits', 52, 0.3, 14, 0.2, {'piece': 180}),
  ('Mango', 'Fruits', 60, 0.8, 15, 0.4, {}),
  ('Orange', 'Fruits', 47, 0.9, 12, 0.1, {'piece': 130}),
  ('Papaya', 'Fruits', 43, 0.5, 11, 0.3, {}),
  ('Dates, dried', 'Fruits', 282, 2.5, 75, 0.4, {'piece': 8}),
  ('Paneer', 'Dairy and alternatives', 283, 18, 3.3, 22, {}),
  ('Curd, whole milk', 'Dairy and alternatives', 62, 3.3, 4.7, 3.3, {}),
  ('Greek yogurt, plain', 'Dairy and alternatives', 97, 9, 4, 5, {}),
  ('Cheese slice', 'Dairy and alternatives', 310, 18, 6, 24, {'slice': 20}),
  ('Tofu, firm', 'Dairy and alternatives', 120, 13, 3, 7, {}),
  ('Whey protein powder', 'Dairy and alternatives', 390, 78, 8, 5, {}),
  ('Ghee', 'Dairy and alternatives', 900, 0, 0, 100, {'teaspoon': 5}),
  ('Egg, boiled', 'Eggs', 155, 12.6, 1.1, 10.6, {'piece': 50}),
  ('Egg white, boiled', 'Eggs', 52, 11, 0.7, 0.2, {'piece': 33}),
  ('Omelette', 'Eggs', 185, 12, 1, 14.5, {}),
  ('Chicken breast, cooked', 'Meat and fish', 165, 31, 0, 3.6, {}),
  ('Chicken curry', 'Meat and fish', 150, 14, 4.5, 8.5, {}),
  ('Mutton curry', 'Meat and fish', 190, 15, 4, 12.8, {}),
  ('Fish, cooked', 'Meat and fish', 130, 23, 0, 4, {}),
  ('Fish curry', 'Meat and fish', 125, 14, 4, 6, {}),
  ('Tuna, canned in water', 'Meat and fish', 116, 26, 0, 1, {}),
  ('Peanut butter', 'Snacks', 590, 25, 20, 50, {'tablespoon': 16}),
  ('Peanuts, roasted', 'Snacks', 585, 24, 21, 49, {}),
  ('Almonds', 'Snacks', 579, 21, 22, 50, {'piece': 1.2}),
  ('Roasted chana', 'Snacks', 370, 21, 58, 6, {}),
  ('Samosa', 'Snacks', 310, 5, 33, 17.5, {'piece': 90}),
  ('Biscuits, plain', 'Snacks', 450, 7, 74, 14, {'piece': 8}),
  ('Cooking oil', 'Snacks', 900, 0, 0, 100, {'teaspoon': 5}),
  ('Sugar', 'Snacks', 400, 0, 100, 0, {'teaspoon': 4}),
  ('Milk, whole', 'Drinks', 65, 3.3, 4.8, 3.6, {}),
  ('Milk, toned', 'Drinks', 58, 3.2, 4.8, 3, {}),
  ('Tea with milk and sugar', 'Drinks', 40, 1, 6.5, 1.1, {}),
  ('Coffee with milk and sugar', 'Drinks', 43, 1.2, 6.8, 1.2, {}),
  ('Lassi, sweet', 'Drinks', 75, 2.5, 11, 2.3, {}),
  ('Buttermilk', 'Drinks', 20, 1, 2, 0.8, {}),
];

Future<void> seedFoods(DatabaseExecutor db) async {
  final batch = db.batch();
  var id = 0;
  for (final (name, category, kcal, protein, carbs, fat, units) in seedFoodList) {
    id++;
    batch.insert('foods', {
      'id': id,
      'name': name,
      'category': category,
      'calories_per_100g': kcal,
      'protein_per_100g': protein,
      'carbs_per_100g': carbs,
      'fat_per_100g': fat,
      'source': seedSource,
      'source_version': seedVersion,
      'source_ref': name,
      'quality': 'typical_recipe',
    });
    units.forEach((label, grams) {
      batch.insert('serving_units', {'food_id': id, 'label': label, 'grams': grams});
    });
  }
  await batch.commit(noResult: true);
}
