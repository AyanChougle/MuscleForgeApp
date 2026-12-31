import 'package:sqflite/sqflite.dart';

/// Starter foods with typical per-100 g values as served, rounded. They are
/// general approximations, not taken from a licensed database, and the app
/// labels every one as a typical value and shows a likely range.
const seedSource = 'MuscleForge starter set';
const seedVersion = '2027-01';

class SeedFood {
  final String name, category;
  final double kcal, protein, carbs, fat;

  /// How far a real kitchen usually lands from these calories, as a fraction.
  final double spread;

  /// Fat in g per 100 g that separates light from usual cooking; 0 when oil
  /// and ghee do not vary.
  final double oil;

  /// Typical household portions in grams. Users can replace them.
  final Map<String, double> units;

  /// Adds a small and a large piece.
  final bool sizes;

  /// Other names and spellings used in search and voice.
  final String aka;

  const SeedFood(
    this.name,
    this.category,
    this.kcal,
    this.protein,
    this.carbs,
    this.fat, {
    required this.spread,
    this.oil = 0,
    this.units = const {},
    this.sizes = false,
    this.aka = '',
  });

  Map<String, double> get portions {
    final p = units['piece'];
    if (!sizes || p == null) return units;
    double r(double g) => (g / 5).round() * 5.0;
    return {...units, 'small piece': r(p * 0.75), 'large piece': r(p * 1.4)};
  }
}

const seedFoodList = <SeedFood>[
  SeedFood('Rice, cooked', 'Rice and grains', 130, 2.7, 28, 0.3, spread: 0.1, units: {'katori': 130, 'plate': 200}, aka: 'chawal steamed plain'),
  SeedFood('Brown rice, cooked', 'Rice and grains', 123, 2.7, 25.6, 1, spread: 0.1, units: {'katori': 130}),
  SeedFood('Chapati', 'Rice and grains', 300, 9.8, 56, 4, spread: 0.1, units: {'piece': 40}, sizes: true, aka: 'roti phulka fulka'),
  SeedFood('Paratha, plain', 'Rice and grains', 326, 7, 45, 13, spread: 0.22, oil: 3, units: {'piece': 70}, sizes: true, aka: 'parantha parotha'),
  SeedFood('Naan', 'Rice and grains', 290, 9, 50, 6, spread: 0.1, units: {'piece': 90}, sizes: true),
  SeedFood('Bread, white', 'Rice and grains', 265, 9, 49, 3.2, spread: 0.1, units: {'slice': 28}),
  SeedFood('Bread, whole wheat', 'Rice and grains', 250, 12, 43, 3.5, spread: 0.1, units: {'slice': 30}),
  SeedFood('Oats, dry', 'Rice and grains', 380, 13, 67, 7, spread: 0.1, units: {'katori': 40}),
  SeedFood('Poha, cooked', 'Regional dishes', 138, 2.5, 24, 3.5, spread: 0.22, oil: 1.5, units: {'plate': 180, 'katori': 100}, aka: 'pohe aval'),
  SeedFood('Upma', 'Regional dishes', 130, 3.2, 19, 4.6, spread: 0.22, oil: 2, units: {'plate': 200, 'katori': 130}, aka: 'uppit rava'),
  SeedFood('Idli', 'Regional dishes', 135, 4.5, 28, 0.6, spread: 0.15, units: {'piece': 40}, sizes: true, aka: 'idly'),
  SeedFood('Dosa, plain', 'Regional dishes', 170, 4, 29, 4, spread: 0.22, oil: 2, units: {'piece': 85}, sizes: true, aka: 'dosai sada'),
  SeedFood('Khichdi', 'Regional dishes', 115, 4, 18, 3, spread: 0.22, oil: 1.5, units: {'bowl': 250, 'katori': 150}, aka: 'khichri'),
  SeedFood('Biryani, vegetable', 'Regional dishes', 150, 3.5, 23, 5, spread: 0.22, oil: 2, units: {'plate': 300, 'katori': 140}, aka: 'veg biriyani'),
  SeedFood('Biryani, chicken', 'Regional dishes', 165, 9, 18, 6.2, spread: 0.22, oil: 2, units: {'plate': 350, 'katori': 150}, aka: 'hyderabadi biriyani'),
  SeedFood('Toor dal, cooked', 'Dal and legumes', 110, 6, 16, 2.5, spread: 0.22, oil: 1.5, units: {'katori': 150, 'bowl': 250}, aka: 'arhar tur daal'),
  SeedFood('Moong dal, cooked', 'Dal and legumes', 105, 6.5, 15, 2.2, spread: 0.22, oil: 1.5, units: {'katori': 150, 'bowl': 250}, aka: 'mung daal'),
  SeedFood('Masoor dal, cooked', 'Dal and legumes', 110, 7, 16, 2.2, spread: 0.22, oil: 1.5, units: {'katori': 150, 'bowl': 250}, aka: 'daal'),
  SeedFood('Chana dal, cooked', 'Dal and legumes', 130, 7, 19, 3, spread: 0.22, oil: 1.5, units: {'katori': 150, 'bowl': 250}, aka: 'daal'),
  SeedFood('Dal makhani', 'Dal and legumes', 140, 6, 14, 6.8, spread: 0.22, oil: 2, units: {'katori': 150, 'bowl': 250}),
  SeedFood('Rajma, cooked', 'Dal and legumes', 126, 6.5, 18, 3.2, spread: 0.22, oil: 1.5, units: {'katori': 150, 'bowl': 250}, aka: 'rajmah kidney beans'),
  SeedFood('Chole, cooked', 'Dal and legumes', 145, 6.8, 19, 4.8, spread: 0.22, oil: 2, units: {'katori': 150, 'bowl': 250}, aka: 'chana masala chickpea'),
  SeedFood('Sambar', 'Dal and legumes', 65, 2.8, 9, 2, spread: 0.22, oil: 1, units: {'katori': 150, 'bowl': 250}, aka: 'sambhar'),
  SeedFood('Soya chunks, dry', 'Dal and legumes', 345, 52, 33, 0.5, spread: 0.1, aka: 'nutrela meal maker'),
  SeedFood('Sprouts, moong', 'Dal and legumes', 35, 3.5, 6, 0.2, spread: 0.1),
  SeedFood('Rajma, dry', 'Dal and legumes', 340, 23, 60, 1.2, spread: 0.1),
  SeedFood('Potato, boiled', 'Vegetables', 87, 1.9, 20, 0.1, spread: 0.1, aka: 'aloo'),
  SeedFood('Onion', 'Vegetables', 40, 1.1, 9, 0.1, spread: 0.1),
  SeedFood('Tomato', 'Vegetables', 18, 0.9, 3.9, 0.2, spread: 0.1),
  SeedFood('Cucumber', 'Vegetables', 15, 0.7, 3.6, 0.1, spread: 0.1),
  SeedFood('Spinach, cooked', 'Vegetables', 23, 3, 3.8, 0.3, spread: 0.1),
  SeedFood('Mixed vegetable sabzi', 'Vegetables', 95, 2.5, 10, 5, spread: 0.22, oil: 2, units: {'katori': 120}, aka: 'bhaji subzi'),
  SeedFood('Aloo gobi', 'Vegetables', 100, 2.4, 12, 5, spread: 0.22, oil: 2, units: {'katori': 120}, aka: 'cauliflower potato'),
  SeedFood('Bhindi sabzi', 'Vegetables', 105, 2.2, 9, 6.8, spread: 0.22, oil: 2.5, units: {'katori': 120}, aka: 'okra'),
  SeedFood('Banana', 'Fruits', 89, 1.1, 23, 0.3, spread: 0.1, units: {'piece': 118}),
  SeedFood('Apple', 'Fruits', 52, 0.3, 14, 0.2, spread: 0.1, units: {'piece': 180}),
  SeedFood('Mango', 'Fruits', 60, 0.8, 15, 0.4, spread: 0.1),
  SeedFood('Orange', 'Fruits', 47, 0.9, 12, 0.1, spread: 0.1, units: {'piece': 130}),
  SeedFood('Papaya', 'Fruits', 43, 0.5, 11, 0.3, spread: 0.1),
  SeedFood('Dates, dried', 'Fruits', 282, 2.5, 75, 0.4, spread: 0.1, units: {'piece': 8}),
  SeedFood('Paneer', 'Dairy and alternatives', 283, 18, 3.3, 22, spread: 0.08),
  SeedFood('Curd, whole milk', 'Dairy and alternatives', 62, 3.3, 4.7, 3.3, spread: 0.08, units: {'katori': 120}, aka: 'dahi yogurt'),
  SeedFood('Greek yogurt, plain', 'Dairy and alternatives', 97, 9, 4, 5, spread: 0.08),
  SeedFood('Cheese slice', 'Dairy and alternatives', 310, 18, 6, 24, spread: 0.08, units: {'slice': 20}),
  SeedFood('Tofu, firm', 'Dairy and alternatives', 120, 13, 3, 7, spread: 0.08),
  SeedFood('Whey protein powder', 'Dairy and alternatives', 390, 78, 8, 5, spread: 0.08),
  SeedFood('Ghee', 'Dairy and alternatives', 900, 0, 0, 100, spread: 0.08, units: {'teaspoon': 5}),
  SeedFood('Egg, boiled', 'Eggs', 155, 12.6, 1.1, 10.6, spread: 0.07, units: {'piece': 50}, aka: 'anda'),
  SeedFood('Egg white, boiled', 'Eggs', 52, 11, 0.7, 0.2, spread: 0.07, units: {'piece': 33}),
  SeedFood('Omelette', 'Eggs', 185, 12, 1, 14.5, spread: 0.22, oil: 3, units: {'2-egg omelette': 120}, aka: 'omelet anda'),
  SeedFood('Chicken breast, cooked', 'Meat and fish', 165, 31, 0, 3.6, spread: 0.12),
  SeedFood('Chicken curry', 'Meat and fish', 150, 14, 4.5, 8.5, spread: 0.22, oil: 2.5, units: {'katori': 150, 'bowl': 250}),
  SeedFood('Mutton curry', 'Meat and fish', 190, 15, 4, 12.8, spread: 0.22, oil: 2.5, units: {'katori': 150, 'bowl': 250}),
  SeedFood('Fish, cooked', 'Meat and fish', 130, 23, 0, 4, spread: 0.12, aka: 'machli'),
  SeedFood('Fish curry', 'Meat and fish', 125, 14, 4, 6, spread: 0.22, oil: 2, units: {'katori': 150, 'bowl': 250}),
  SeedFood('Tuna, canned in water', 'Meat and fish', 116, 26, 0, 1, spread: 0.12),
  SeedFood('Peanut butter', 'Snacks', 590, 25, 20, 50, spread: 0.1, units: {'tablespoon': 16}),
  SeedFood('Peanuts, roasted', 'Snacks', 585, 24, 21, 49, spread: 0.1),
  SeedFood('Almonds', 'Snacks', 579, 21, 22, 50, spread: 0.1, units: {'piece': 1.2}),
  SeedFood('Roasted chana', 'Snacks', 370, 21, 58, 6, spread: 0.1, aka: 'bhuna'),
  SeedFood('Samosa', 'Snacks', 310, 5, 33, 17.5, spread: 0.25, units: {'piece': 90}, sizes: true),
  SeedFood('Biscuits, plain', 'Snacks', 450, 7, 74, 14, spread: 0.1, units: {'piece': 8}),
  SeedFood('Cooking oil', 'Snacks', 900, 0, 0, 100, spread: 0.1, units: {'teaspoon': 5}),
  SeedFood('Sugar', 'Snacks', 400, 0, 100, 0, spread: 0.1, units: {'teaspoon': 4}),
  SeedFood('Milk, whole', 'Drinks', 65, 3.3, 4.8, 3.6, spread: 0.15, units: {'glass': 240}, aka: 'doodh'),
  SeedFood('Milk, toned', 'Drinks', 58, 3.2, 4.8, 3, spread: 0.15, units: {'glass': 240}, aka: 'doodh'),
  SeedFood('Tea with milk and sugar', 'Drinks', 40, 1, 6.5, 1.1, spread: 0.15, units: {'cup': 120}, aka: 'chai'),
  SeedFood('Coffee with milk and sugar', 'Drinks', 43, 1.2, 6.8, 1.2, spread: 0.15, units: {'cup': 120}, aka: 'filter kaapi'),
  SeedFood('Lassi, sweet', 'Drinks', 75, 2.5, 11, 2.3, spread: 0.15, units: {'glass': 240}),
  SeedFood('Buttermilk', 'Drinks', 20, 1, 2, 0.8, spread: 0.15, units: {'glass': 240}, aka: 'chaas chaach mattha'),
  SeedFood('Biryani, mutton', 'Regional dishes', 180, 9, 17.5, 8.2, spread: 0.25, oil: 2.5, units: {'plate': 350, 'katori': 150}, aka: 'gosht biriyani lamb'),
  SeedFood('Biryani, egg', 'Regional dishes', 160, 6.5, 20, 6, spread: 0.22, oil: 2, units: {'plate': 330, 'katori': 150}, aka: 'anda biriyani'),
  SeedFood('Biryani, paneer', 'Regional dishes', 180, 6.5, 21, 7.8, spread: 0.25, oil: 2, units: {'plate': 320, 'katori': 140}, aka: 'biriyani'),
  SeedFood('Pulao, vegetable', 'Regional dishes', 135, 2.8, 23, 3.5, spread: 0.22, oil: 1.5, units: {'plate': 280, 'katori': 140}, aka: 'pulav pilaf matar peas veg'),
  SeedFood('Pulao, chicken', 'Regional dishes', 155, 9, 18, 5.2, spread: 0.22, oil: 2, units: {'plate': 320, 'katori': 150}, aka: 'pulav pilaf yakhni'),
  SeedFood('Pulao, paneer', 'Regional dishes', 165, 5.5, 21, 6.5, spread: 0.22, oil: 2, units: {'plate': 300, 'katori': 140}, aka: 'pulav pilaf'),
  SeedFood('Jeera rice', 'Regional dishes', 150, 2.8, 26, 3.8, spread: 0.2, oil: 1.5, units: {'plate': 220, 'katori': 130}, aka: 'cumin'),
  SeedFood('Lemon rice', 'Regional dishes', 165, 3, 26, 5.5, spread: 0.22, oil: 2, units: {'plate': 250, 'katori': 130}, aka: 'chitranna nimmakaya'),
  SeedFood('Curd rice', 'Regional dishes', 115, 3.3, 17, 3.7, spread: 0.18, oil: 1, units: {'bowl': 250, 'katori': 150}, aka: 'dahi chawal thayir sadam'),
  SeedFood('Tamarind rice', 'Regional dishes', 175, 3, 28, 5.7, spread: 0.22, oil: 2, units: {'plate': 250, 'katori': 130}, aka: 'puliyogare pulihora'),
  SeedFood('Tomato rice', 'Regional dishes', 145, 2.8, 24, 4.2, spread: 0.22, oil: 1.5, units: {'plate': 250, 'katori': 130}, aka: 'thakkali'),
  SeedFood('Coconut rice', 'Regional dishes', 185, 3.2, 26, 7.5, spread: 0.22, oil: 2, units: {'plate': 250, 'katori': 130}, aka: 'thengai'),
  SeedFood('Bisi bele bath', 'Regional dishes', 125, 3.8, 18, 4.2, spread: 0.22, oil: 1.5, units: {'bowl': 300, 'katori': 150}, aka: 'bhath'),
  SeedFood('Pongal', 'Regional dishes', 140, 4, 18, 5.8, spread: 0.25, oil: 2, units: {'bowl': 250, 'katori': 150}, aka: 'ven khara'),
  SeedFood('Fried rice, vegetable', 'Regional dishes', 160, 3.5, 25, 5, spread: 0.25, oil: 2, units: {'plate': 300, 'katori': 140}, aka: 'veg chinese'),
  SeedFood('Fried rice, egg', 'Regional dishes', 170, 6, 23, 6, spread: 0.25, oil: 2, units: {'plate': 300, 'katori': 140}, aka: 'anda chinese'),
  SeedFood('Fried rice, chicken', 'Regional dishes', 175, 8.5, 22, 5.8, spread: 0.25, oil: 2, units: {'plate': 320, 'katori': 140}, aka: 'chinese'),
  SeedFood('Rava idli', 'Regional dishes', 170, 4.5, 27, 4.8, spread: 0.18, oil: 1, units: {'piece': 55}, sizes: true, aka: 'idly sooji suji'),
  SeedFood('Masala dosa', 'Regional dishes', 165, 3.6, 25, 5.6, spread: 0.25, oil: 2, units: {'piece': 180}, sizes: true, aka: 'dosai aloo'),
  SeedFood('Egg dosa', 'Regional dishes', 185, 7.5, 21, 7.8, spread: 0.22, oil: 2, units: {'piece': 130}, sizes: true, aka: 'dosai anda mutta'),
  SeedFood('Ghee roast dosa', 'Regional dishes', 270, 5, 36, 11.8, spread: 0.25, oil: 3, units: {'piece': 110}, sizes: true, aka: 'dosai paper'),
  SeedFood('Rava dosa', 'Regional dishes', 215, 4.5, 30, 8.5, spread: 0.25, oil: 3, units: {'piece': 110}, sizes: true, aka: 'dosai sooji suji'),
  SeedFood('Set dosa', 'Regional dishes', 160, 4.2, 28, 3.4, spread: 0.2, oil: 1.5, units: {'piece': 70}, aka: 'dosai sponge'),
  SeedFood('Onion dosa', 'Regional dishes', 170, 4, 27, 5, spread: 0.22, oil: 2, units: {'piece': 110}, sizes: true, aka: 'dosai pyaz'),
  SeedFood('Paneer dosa', 'Regional dishes', 205, 7, 24, 9, spread: 0.25, oil: 2.5, units: {'piece': 190}, sizes: true, aka: 'dosai'),
  SeedFood('Cheese dosa', 'Regional dishes', 240, 8, 27, 11, spread: 0.25, oil: 2.5, units: {'piece': 150}, sizes: true, aka: 'dosai'),
  SeedFood('Neer dosa', 'Regional dishes', 130, 2.4, 26, 1.8, spread: 0.15, oil: 1, units: {'piece': 45}, aka: 'dosai'),
  SeedFood('Pesarattu', 'Regional dishes', 170, 8, 23, 5, spread: 0.22, oil: 2, units: {'piece': 110}, sizes: true, aka: 'moong dosa green gram'),
  SeedFood('Uttapam', 'Regional dishes', 165, 4.5, 26, 4.8, spread: 0.22, oil: 2, units: {'piece': 150}, sizes: true, aka: 'oothappam uthappam'),
  SeedFood('Appam', 'Regional dishes', 140, 2.5, 27, 2.4, spread: 0.15, units: {'piece': 70}, aka: 'palappam'),
  SeedFood('Medu vada', 'Regional dishes', 290, 9.5, 30, 14.5, spread: 0.25, oil: 4, units: {'piece': 50}, sizes: true, aka: 'wada vadai urad'),
  SeedFood('Puttu', 'Regional dishes', 165, 3, 34, 1.8, spread: 0.15, units: {'piece': 120}),
  SeedFood('Rasam', 'Regional dishes', 30, 1.2, 4.5, 0.8, spread: 0.3, units: {'katori': 150}, aka: 'charu saaru'),
  SeedFood('Coconut chutney', 'Regional dishes', 200, 3.5, 9, 17, spread: 0.25, units: {'tablespoon': 20, 'katori': 80}, aka: 'nariyal'),
  SeedFood('Tomato chutney', 'Regional dishes', 75, 1.5, 8, 4.2, spread: 0.3, units: {'tablespoon': 20}, aka: 'onion thakkali'),
  SeedFood('Mint chutney', 'Regional dishes', 45, 2, 6.5, 1.2, spread: 0.25, units: {'tablespoon': 15}, aka: 'pudina green hari coriander'),
  SeedFood('Chapati with ghee', 'Rice and grains', 335, 9.5, 54, 9, spread: 0.15, oil: 3, units: {'piece': 42}, sizes: true, aka: 'roti phulka butter'),
  SeedFood('Aloo paratha', 'Rice and grains', 230, 5, 33, 8.6, spread: 0.25, oil: 3, units: {'piece': 120}, sizes: true, aka: 'parantha potato'),
  SeedFood('Paneer paratha', 'Rice and grains', 265, 9.5, 30, 12, spread: 0.25, oil: 3, units: {'piece': 120}, sizes: true, aka: 'parantha'),
  SeedFood('Gobi paratha', 'Rice and grains', 215, 5, 31, 8, spread: 0.25, oil: 3, units: {'piece': 120}, sizes: true, aka: 'parantha cauliflower'),
  SeedFood('Thepla', 'Rice and grains', 300, 8, 43, 10.5, spread: 0.2, oil: 3, units: {'piece': 40}, aka: 'methi'),
  SeedFood('Butter naan', 'Rice and grains', 310, 8.5, 48, 9.5, spread: 0.2, oil: 2.5, units: {'piece': 95}, sizes: true, aka: 'garlic'),
  SeedFood('Tandoori roti', 'Rice and grains', 270, 8.8, 54, 2.2, spread: 0.12, units: {'piece': 60}, sizes: true),
  SeedFood('Rumali roti', 'Rice and grains', 285, 8.5, 55, 3.5, spread: 0.15, units: {'piece': 60}, aka: 'roomali'),
  SeedFood('Puri', 'Rice and grains', 335, 7, 45, 14, spread: 0.25, oil: 4, units: {'piece': 25}, sizes: true, aka: 'poori'),
  SeedFood('Bhatura', 'Rice and grains', 320, 7.5, 45, 12.2, spread: 0.25, oil: 4, units: {'piece': 90}, sizes: true, aka: 'bhature'),
  SeedFood('Kulcha', 'Rice and grains', 290, 8.5, 50, 6, spread: 0.2, oil: 2, units: {'piece': 90}, aka: 'amritsari'),
  SeedFood('Kerala parotta', 'Rice and grains', 330, 7, 44, 14, spread: 0.25, oil: 4, units: {'piece': 80}, sizes: true, aka: 'barotta malabar porotta'),
  SeedFood('Jowar bhakri', 'Rice and grains', 240, 7, 49, 1.8, spread: 0.12, units: {'piece': 70}, sizes: true, aka: 'sorghum jolada rotti'),
  SeedFood('Bajra bhakri', 'Rice and grains', 250, 7.5, 48, 3.2, spread: 0.12, units: {'piece': 70}, sizes: true, aka: 'rotla millet'),
  SeedFood('Pav', 'Rice and grains', 280, 8.5, 51, 4.5, spread: 0.1, units: {'piece': 40}, aka: 'bun ladi'),
  SeedFood('Dal tadka', 'Dal and legumes', 120, 6, 15, 4, spread: 0.22, oil: 2, units: {'katori': 150, 'bowl': 250}, aka: 'fry daal yellow'),
  SeedFood('Kadhi', 'Dal and legumes', 80, 3, 7, 4.5, spread: 0.25, oil: 1.5, units: {'katori': 150, 'bowl': 250}, aka: 'curry gujarati punjabi'),
  SeedFood('Soya chunks curry', 'Dal and legumes', 130, 11, 9, 5.5, spread: 0.22, oil: 2, units: {'katori': 150}, aka: 'nutrela'),
  SeedFood('Palak paneer', 'Dairy and alternatives', 150, 8, 5.5, 10.8, spread: 0.25, oil: 2.5, units: {'katori': 150, 'bowl': 250}, aka: 'saag spinach'),
  SeedFood('Paneer butter masala', 'Dairy and alternatives', 220, 8, 8, 17.5, spread: 0.25, oil: 4, units: {'katori': 150, 'bowl': 250}, aka: 'makhani'),
  SeedFood('Matar paneer', 'Dairy and alternatives', 155, 7.5, 9, 10, spread: 0.25, oil: 2.5, units: {'katori': 150, 'bowl': 250}, aka: 'mutter peas'),
  SeedFood('Kadai paneer', 'Dairy and alternatives', 185, 9, 7, 13.5, spread: 0.25, oil: 3, units: {'katori': 150, 'bowl': 250}, aka: 'kadhai karahi'),
  SeedFood('Shahi paneer', 'Dairy and alternatives', 215, 8, 9, 16.5, spread: 0.25, oil: 4, units: {'katori': 150, 'bowl': 250}),
  SeedFood('Paneer bhurji', 'Dairy and alternatives', 210, 13, 5, 15.5, spread: 0.22, oil: 3, units: {'katori': 120}, aka: 'scrambled'),
  SeedFood('Paneer tikka', 'Dairy and alternatives', 220, 14, 6, 15.5, spread: 0.2, oil: 2, units: {'piece': 35, 'plate': 210}, aka: 'grilled'),
  SeedFood('Raita', 'Dairy and alternatives', 55, 2.8, 5, 2.7, spread: 0.15, units: {'katori': 120}, aka: 'cucumber dahi'),
  SeedFood('Boondi raita', 'Dairy and alternatives', 110, 3.5, 10, 6.2, spread: 0.2, units: {'katori': 120}),
  SeedFood('Butter', 'Dairy and alternatives', 720, 0.9, 0.1, 80, spread: 0.03, units: {'teaspoon': 5, 'tablespoon': 14}, aka: 'makhan'),
  SeedFood('Malai kofta', 'Vegetables', 220, 5.5, 13, 16, spread: 0.25, oil: 4, units: {'katori': 150}),
  SeedFood('Baingan bharta', 'Vegetables', 90, 2, 8, 5.5, spread: 0.25, oil: 2, units: {'katori': 130}, aka: 'brinjal eggplant'),
  SeedFood('Aloo matar', 'Vegetables', 100, 3, 13, 4, spread: 0.25, oil: 2, units: {'katori': 150}, aka: 'potato peas'),
  SeedFood('Dum aloo', 'Vegetables', 130, 2.5, 15, 6.7, spread: 0.25, oil: 2.5, units: {'katori': 150}, aka: 'kashmiri potato'),
  SeedFood('Vegetable kurma', 'Vegetables', 130, 3, 10, 8.8, spread: 0.25, oil: 2, units: {'katori': 150}, aka: 'korma veg'),
  SeedFood('Mushroom masala', 'Vegetables', 100, 3.5, 6, 7, spread: 0.25, oil: 2.5, units: {'katori': 150}),
  SeedFood('Avial', 'Vegetables', 110, 2.5, 8, 7.6, spread: 0.25, oil: 1.5, units: {'katori': 130}, aka: 'aviyal'),
  SeedFood('Lauki sabzi', 'Vegetables', 60, 1.2, 5.5, 3.7, spread: 0.25, oil: 2, units: {'katori': 130}, aka: 'dudhi bottle gourd ghiya'),
  SeedFood('Cabbage sabzi', 'Vegetables', 80, 2, 8, 4.5, spread: 0.25, oil: 2, units: {'katori': 120}, aka: 'patta gobi poriyal'),
  SeedFood('Egg curry', 'Eggs', 145, 8.5, 5, 10.2, spread: 0.22, oil: 2.5, units: {'katori': 170, 'bowl': 270}, aka: 'anda masala mutta'),
  SeedFood('Egg bhurji', 'Eggs', 190, 12, 3, 14.5, spread: 0.2, oil: 3, units: {'katori': 120}, aka: 'anda scrambled'),
  SeedFood('Butter chicken', 'Meat and fish', 170, 12, 5.5, 11.2, spread: 0.25, oil: 3, units: {'katori': 160, 'bowl': 260}, aka: 'murgh makhani'),
  SeedFood('Chicken tikka', 'Meat and fish', 155, 23, 3, 5.6, spread: 0.18, oil: 1.5, units: {'piece': 35, 'plate': 210}, aka: 'grilled murgh'),
  SeedFood('Chicken tikka masala', 'Meat and fish', 155, 12.5, 5, 9.5, spread: 0.25, oil: 3, units: {'katori': 160, 'bowl': 260}, aka: 'murgh'),
  SeedFood('Tandoori chicken', 'Meat and fish', 165, 24, 3, 6.2, spread: 0.18, oil: 1.5, units: {'piece': 110}, aka: 'leg murgh'),
  SeedFood('Chicken korma', 'Meat and fish', 185, 13, 6, 12, spread: 0.25, oil: 3, units: {'katori': 160, 'bowl': 260}, aka: 'kurma murgh'),
  SeedFood('Kadai chicken', 'Meat and fish', 155, 14, 4.5, 9, spread: 0.25, oil: 3, units: {'katori': 160, 'bowl': 260}, aka: 'kadhai karahi murgh'),
  SeedFood('Chilli chicken', 'Meat and fish', 205, 15, 11, 11, spread: 0.25, oil: 3, units: {'plate': 200}, aka: 'chinese'),
  SeedFood('Chicken 65', 'Meat and fish', 240, 20, 10, 13.5, spread: 0.25, oil: 4, units: {'plate': 180}, aka: 'fried'),
  SeedFood('Mutton rogan josh', 'Meat and fish', 175, 15, 4, 11, spread: 0.25, oil: 3, units: {'katori': 160, 'bowl': 260}, aka: 'gosht lamb'),
  SeedFood('Keema', 'Meat and fish', 200, 16, 4, 13.3, spread: 0.25, oil: 3, units: {'katori': 140}, aka: 'kheema mince qeema'),
  SeedFood('Seekh kebab', 'Meat and fish', 215, 17, 5, 14, spread: 0.22, oil: 2, units: {'piece': 60}, aka: 'mutton kabab'),
  SeedFood('Fish fry', 'Meat and fish', 215, 20, 7, 12, spread: 0.25, oil: 4, units: {'piece': 90}, aka: 'machli tawa'),
  SeedFood('Prawn masala', 'Meat and fish', 130, 14, 4.5, 6.2, spread: 0.25, oil: 2.5, units: {'katori': 150}, aka: 'jhinga shrimp curry'),
  SeedFood('Vada pav', 'Snacks', 270, 6.5, 38, 10.2, spread: 0.22, oil: 3, units: {'piece': 150}, aka: 'wada batata'),
  SeedFood('Batata vada', 'Snacks', 245, 5, 29, 12, spread: 0.25, oil: 4, units: {'piece': 60}, aka: 'bonda wada aloo'),
  SeedFood('Pav bhaji', 'Snacks', 160, 4.2, 22, 6, spread: 0.25, oil: 2.5, units: {'plate': 350}, aka: 'bhaji butter'),
  SeedFood('Misal pav', 'Snacks', 165, 6, 22, 6, spread: 0.25, oil: 2.5, units: {'plate': 350}, aka: 'usal'),
  SeedFood('Chole bhature', 'Snacks', 230, 6.5, 29, 9.8, spread: 0.25, oil: 3, units: {'plate': 350}, aka: 'chana'),
  SeedFood('Pani puri', 'Snacks', 190, 4, 28, 7, spread: 0.25, units: {'piece': 25}, aka: 'golgappa puchka gupchup'),
  SeedFood('Bhel puri', 'Snacks', 190, 5, 31, 5, spread: 0.2, units: {'plate': 150}, aka: 'chaat'),
  SeedFood('Sev puri', 'Snacks', 260, 5.5, 32, 12, spread: 0.22, units: {'plate': 150}, aka: 'chaat'),
  SeedFood('Dahi puri', 'Snacks', 180, 4.5, 24, 7.2, spread: 0.22, units: {'plate': 180}, aka: 'chaat'),
  SeedFood('Dahi vada', 'Snacks', 165, 6, 18, 7.5, spread: 0.25, oil: 2, units: {'piece': 80}, aka: 'bhalla wada'),
  SeedFood('Kachori', 'Snacks', 380, 7.5, 43, 19.5, spread: 0.22, oil: 4, units: {'piece': 60}, aka: 'pyaz moong'),
  SeedFood('Onion pakora', 'Snacks', 305, 7, 31, 17, spread: 0.25, oil: 4, units: {'plate': 100}, aka: 'bhajiya bhaji pakoda kanda'),
  SeedFood('Bread pakora', 'Snacks', 270, 7, 29, 14, spread: 0.25, oil: 4, units: {'piece': 110}, aka: 'pakoda'),
  SeedFood('Dhokla', 'Snacks', 160, 6.5, 24, 4.2, spread: 0.2, oil: 1.5, units: {'piece': 40}, aka: 'khaman'),
  SeedFood('Sabudana khichdi', 'Snacks', 195, 3, 31, 6.5, spread: 0.25, oil: 2.5, units: {'plate': 200, 'katori': 130}, aka: 'sago'),
  SeedFood('Sabudana vada', 'Snacks', 290, 5, 37, 13.5, spread: 0.25, oil: 4, units: {'piece': 45}, aka: 'sago wada'),
  SeedFood('Momos, vegetable', 'Snacks', 155, 4.5, 26, 3.6, spread: 0.2, units: {'piece': 25}, aka: 'dumpling veg steamed'),
  SeedFood('Momos, chicken', 'Snacks', 175, 9, 23, 5, spread: 0.2, units: {'piece': 25}, aka: 'dumpling steamed'),
  SeedFood('Hakka noodles', 'Snacks', 165, 4.5, 24, 5.6, spread: 0.25, oil: 2.5, units: {'plate': 280}, aka: 'chowmein chinese'),
  SeedFood('Maggi, cooked', 'Snacks', 140, 3.3, 20, 5.2, spread: 0.12, units: {'bowl': 280}, aka: 'instant noodles'),
  SeedFood('Gobi manchurian', 'Snacks', 195, 4, 20, 11, spread: 0.25, oil: 4, units: {'plate': 200}, aka: 'cauliflower chinese'),
  SeedFood('Chicken kathi roll', 'Snacks', 235, 11, 25, 10, spread: 0.25, oil: 3, units: {'piece': 180}, aka: 'frankie kaathi'),
  SeedFood('Murukku', 'Snacks', 500, 9, 58, 26, spread: 0.15, units: {'piece': 12}, aka: 'chakli'),
  SeedFood('Namkeen mixture', 'Snacks', 540, 12, 45, 35, spread: 0.12, units: {'katori': 40}, aka: 'bhujia sev chivda farsan'),
  SeedFood('Gulab jamun', 'Sweets', 320, 5, 48, 12, spread: 0.2, units: {'piece': 45}),
  SeedFood('Rasgulla', 'Sweets', 185, 4.5, 38, 1.6, spread: 0.2, units: {'piece': 50}, aka: 'rosogolla'),
  SeedFood('Rasmalai', 'Sweets', 190, 6.5, 24, 7.5, spread: 0.2, units: {'piece': 60}),
  SeedFood('Jalebi', 'Sweets', 380, 3, 62, 13.5, spread: 0.2, units: {'piece': 35}, aka: 'jilebi'),
  SeedFood('Kheer', 'Sweets', 130, 3.5, 20, 4, spread: 0.2, units: {'katori': 150}, aka: 'payasam rice pudding'),
  SeedFood('Gajar halwa', 'Sweets', 215, 4, 28, 9.8, spread: 0.22, oil: 3, units: {'katori': 120}, aka: 'carrot halva'),
  SeedFood('Sooji halwa', 'Sweets', 270, 3, 37, 12.2, spread: 0.22, oil: 4, units: {'katori': 120}, aka: 'sheera suji kesari halva'),
  SeedFood('Besan ladoo', 'Sweets', 470, 9, 52, 25, spread: 0.15, units: {'piece': 35}, aka: 'laddu laddoo'),
  SeedFood('Motichoor ladoo', 'Sweets', 420, 5, 57, 19, spread: 0.15, units: {'piece': 40}, aka: 'laddu boondi laddoo'),
  SeedFood('Kaju katli', 'Sweets', 440, 9, 55, 20.5, spread: 0.12, units: {'piece': 12}, aka: 'barfi cashew'),
  SeedFood('Milk barfi', 'Sweets', 390, 9, 53, 16, spread: 0.15, units: {'piece': 25}, aka: 'burfi mawa'),
  SeedFood('Mysore pak', 'Sweets', 530, 5, 52, 33.5, spread: 0.15, units: {'piece': 35}),
  SeedFood('Shrikhand', 'Sweets', 240, 6, 38, 7, spread: 0.15, units: {'katori': 100}, aka: 'amrakhand'),
  SeedFood('Puran poli', 'Sweets', 290, 6.5, 52, 6.3, spread: 0.2, oil: 2.5, units: {'piece': 80}, aka: 'holige obbattu'),
  SeedFood('Modak', 'Sweets', 230, 3, 42, 5.5, spread: 0.2, units: {'piece': 45}, aka: 'kozhukattai'),
  SeedFood('Mango lassi', 'Drinks', 90, 2.5, 15, 2.3, spread: 0.15, units: {'glass': 240}),
  SeedFood('Coconut water', 'Drinks', 19, 0.3, 4.4, 0, spread: 0.1, units: {'glass': 240}, aka: 'nariyal pani'),
  SeedFood('Sugarcane juice', 'Drinks', 55, 0.2, 13.5, 0, spread: 0.15, units: {'glass': 240}, aka: 'ganne ka ras'),
  SeedFood('Badam milk', 'Drinks', 100, 3.5, 14, 3.4, spread: 0.15, units: {'glass': 240}, aka: 'almond kesar'),
];

/// Adds missing starter foods and refreshes the values of existing ones.
/// Favourites, the user's own unit weights and all history are kept.
Future<void> syncSeedFoods(DatabaseExecutor db) async {
  for (final f in seedFoodList) {
    final row = {
      'name': f.name,
      'category': f.category,
      'calories_per_100g': f.kcal,
      'protein_per_100g': f.protein,
      'carbs_per_100g': f.carbs,
      'fat_per_100g': f.fat,
      'source_version': seedVersion,
      'quality': 'typical_recipe',
      'spread': f.spread,
      'oil_step': f.oil,
      'aka': f.aka,
    };
    final existing = await db.query(
      'foods',
      columns: ['id'],
      where: 'source = ? AND source_ref = ?',
      whereArgs: [seedSource, f.name],
    );
    final int id;
    if (existing.isEmpty) {
      id = await db.insert('foods', {...row, 'source': seedSource, 'source_ref': f.name});
    } else {
      id = existing.first['id'] as int;
      await db.update('foods', row, where: 'id = ?', whereArgs: [id]);
    }
    for (final u in f.portions.entries) {
      await db.insert('serving_units', {
        'food_id': id,
        'label': u.key,
        'grams': u.value,
        'typical': 1,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      // Weights from version 1 were our guesses, not the user's own.
      await db.update(
        'serving_units',
        {'typical': 1},
        where: 'food_id = ? AND label = ? AND grams = ?',
        whereArgs: [id, u.key, u.value],
      );
    }
  }
}
