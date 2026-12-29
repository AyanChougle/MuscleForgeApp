// lib/data/nutrition_data.dart
import '../models/meal.dart';

final List<Meal> mealLibrary = [
  // ─── BREAKFASTS ───
  const Meal(
    id: 'eggs_oats',
    name: 'Power Oats + Eggs',
    emoji: '🥚',
    mealType: 'breakfast',
    calories: 620,
    proteinG: 38,
    carbsG: 68,
    fatG: 18,
    estimatedCost: 0.80,
    ingredients: [
      Ingredient(name: 'Rolled oats', amount: '1 cup (90g)', cost: 0.20),
      Ingredient(name: 'Whole eggs', amount: '3 large', cost: 0.45),
      Ingredient(name: 'Banana', amount: '1 medium', cost: 0.15),
      Ingredient(name: 'Peanut butter', amount: '1 tbsp', cost: 0.15),
      Ingredient(name: 'Salt', amount: 'pinch', cost: 0.01),
    ],
    instructions: [
      'Cook oats with 2 cups water on medium heat for 5 minutes, stirring occasionally.',
      'In a pan, scramble 3 eggs with a pinch of salt.',
      'Top oats with sliced banana and peanut butter.',
      'Eat eggs alongside.',
    ],
    whyItHelps:
        'Oats provide slow-digesting carbs to fuel morning workouts. Eggs supply '
        'complete protein with all essential amino acids. Banana adds quick energy and '
        'potassium for muscle function. This meal hits your anabolic window post-sleep.',
    prepMinutes: 10,
  ),

  const Meal(
    id: 'peanut_butter_shake',
    name: 'Budget Muscle Shake',
    emoji: '🥛',
    mealType: 'breakfast',
    calories: 550,
    proteinG: 32,
    carbsG: 62,
    fatG: 16,
    estimatedCost: 0.65,
    ingredients: [
      Ingredient(name: 'Whole milk', amount: '2 cups (480ml)', cost: 0.30),
      Ingredient(name: 'Banana', amount: '1 large', cost: 0.15),
      Ingredient(name: 'Oats (blended)', amount: '½ cup', cost: 0.10),
      Ingredient(name: 'Peanut butter', amount: '2 tbsp', cost: 0.20),
      Ingredient(name: 'Honey', amount: '1 tsp', cost: 0.05),
    ],
    instructions: [
      'Blend all ingredients until smooth.',
      'Drink immediately or refrigerate up to 24 hours.',
    ],
    whyItHelps:
        'Milk provides casein and whey protein naturally. Blended oats add complex carbs '
        'without the cost of protein powder. Peanut butter adds healthy fats and extra protein. '
        'Total cost is a fraction of commercial protein shakes.',
    prepMinutes: 3,
  ),

  // ─── LUNCHES ───
  const Meal(
    id: 'chicken_rice_beans',
    name: 'Muscle Rice Bowl',
    emoji: '🍚',
    mealType: 'lunch',
    calories: 720,
    proteinG: 52,
    carbsG: 85,
    fatG: 12,
    estimatedCost: 1.20,
    ingredients: [
      Ingredient(name: 'Chicken breast', amount: '150g', cost: 0.70),
      Ingredient(name: 'White rice (cooked)', amount: '1.5 cups', cost: 0.15),
      Ingredient(name: 'Black beans (canned)', amount: '½ cup', cost: 0.25),
      Ingredient(name: 'Olive oil', amount: '1 tsp', cost: 0.05),
      Ingredient(name: 'Garlic, salt, cumin', amount: 'to taste', cost: 0.05),
    ],
    instructions: [
      'Season chicken breast with garlic, cumin, and salt.',
      'Cook in pan with olive oil for 6–8 min each side until cooked through.',
      'Slice and serve over rice with drained black beans.',
    ],
    whyItHelps:
        'Chicken is the most cost-effective lean protein source per gram. Rice replenishes '
        'muscle glycogen after training. Beans add extra protein and fiber, slowing digestion '
        'for sustained amino acid release. This meal covers ~50% of daily protein needs.',
    prepMinutes: 20,
  ),

  const Meal(
    id: 'tuna_rice',
    name: 'Tuna Power Plate',
    emoji: '🐟',
    mealType: 'lunch',
    calories: 580,
    proteinG: 48,
    carbsG: 70,
    fatG: 8,
    estimatedCost: 1.00,
    ingredients: [
      Ingredient(
          name: 'Canned tuna (in water)',
          amount: '2 cans (170g each)',
          cost: 0.60),
      Ingredient(name: 'White rice (cooked)', amount: '1.5 cups', cost: 0.15),
      Ingredient(name: 'Lemon juice', amount: '1 tbsp', cost: 0.10),
      Ingredient(name: 'Black pepper, salt', amount: 'to taste', cost: 0.05),
    ],
    instructions: [
      'Drain tuna thoroughly.',
      'Season with lemon juice, pepper, and salt.',
      'Serve over rice.',
    ],
    whyItHelps:
        'Canned tuna is arguably the cheapest protein per gram available anywhere. '
        '2 cans provide ~48g of complete protein for around 60 cents. Tuna also provides '
        'omega-3 fatty acids which reduce muscle inflammation and support recovery.',
    prepMinutes: 5,
  ),

  // ─── DINNERS ───
  const Meal(
    id: 'egg_bean_stir',
    name: 'Egg & Bean Stir-Fry',
    emoji: '🍳',
    mealType: 'dinner',
    calories: 640,
    proteinG: 42,
    carbsG: 58,
    fatG: 22,
    estimatedCost: 0.90,
    ingredients: [
      Ingredient(name: 'Whole eggs', amount: '4 large', cost: 0.60),
      Ingredient(name: 'Kidney beans (canned)', amount: '¾ cup', cost: 0.20),
      Ingredient(name: 'Rice (cooked)', amount: '1 cup', cost: 0.10),
      Ingredient(name: 'Oil', amount: '1 tbsp', cost: 0.05),
      Ingredient(name: 'Soy sauce, garlic', amount: 'to taste', cost: 0.05),
    ],
    instructions: [
      'Heat oil in pan on high heat.',
      'Add garlic, then beans. Stir fry 2 minutes.',
      'Push to side, scramble eggs in same pan.',
      'Combine with rice. Add soy sauce to taste.',
    ],
    whyItHelps:
        'Eggs at dinner provide slow-digesting protein for overnight muscle repair. '
        'The combination of egg protein and bean protein creates a complete amino acid profile '
        'comparable to meat. High-calorie density at low cost makes this a bulk-on-a-budget staple.',
    prepMinutes: 12,
  ),

  // ─── SNACKS ───
  const Meal(
    id: 'pb_banana',
    name: 'PB Banana Stack',
    emoji: '🍌',
    mealType: 'snack',
    calories: 320,
    proteinG: 9,
    carbsG: 40,
    fatG: 15,
    estimatedCost: 0.30,
    ingredients: [
      Ingredient(name: 'Banana', amount: '1 large', cost: 0.15),
      Ingredient(name: 'Peanut butter', amount: '2 tbsp', cost: 0.20),
    ],
    instructions: [
      'Slice banana.',
      'Spread or dip in peanut butter.',
    ],
    whyItHelps:
        'The perfect pre-workout snack: banana provides fast carbs to fuel training, '
        'peanut butter adds protein and fats to sustain energy. Also great before bed — '
        'peanut butter slows digestion for overnight protein availability.',
    prepMinutes: 1,
  ),

  const Meal(
    id: 'boiled_eggs_snack',
    name: 'Hard Boiled Eggs',
    emoji: '🥚',
    mealType: 'snack',
    calories: 210,
    proteinG: 18,
    carbsG: 1,
    fatG: 15,
    estimatedCost: 0.45,
    ingredients: [
      Ingredient(name: 'Whole eggs', amount: '3 large', cost: 0.45),
      Ingredient(name: 'Salt, pepper', amount: 'pinch', cost: 0.01),
    ],
    instructions: [
      'Boil water, add eggs gently.',
      'Cook 10–12 minutes for hard boiled.',
      'Cool in ice water. Peel and season.',
    ],
    whyItHelps:
        'The most convenient high-protein portable snack. Prep a week\'s worth on Sunday. '
        'Each egg contains ~6g complete protein, vitamin D (bone health), and choline '
        '(brain function). Eat 2–3 between meals to hit daily protein targets.',
    prepMinutes: 15,
  ),
];

// ─── WEEKLY MEAL PLAN ───
final List<DayMealPlan> weeklyMealPlan = [
  DayMealPlan(
    day: 'Monday',
    meals: [
      mealLibrary[0], // eggs & oats
      mealLibrary[2], // muscle rice bowl
      mealLibrary[5], // snack
      mealLibrary[4], // egg bean stir fry
    ],
  ),
  DayMealPlan(
    day: 'Tuesday',
    meals: [
      mealLibrary[1], // shake
      mealLibrary[3], // tuna plate
      mealLibrary[6], // boiled eggs snack
      mealLibrary[4], // egg bean stir fry
    ],
  ),
  DayMealPlan(
    day: 'Wednesday',
    meals: [
      mealLibrary[0], // eggs & oats
      mealLibrary[2], // muscle rice bowl
      mealLibrary[6], // boiled eggs
      mealLibrary[4], // egg bean stir
    ],
  ),
  DayMealPlan(
    day: 'Thursday',
    meals: [
      mealLibrary[1], // shake
      mealLibrary[3], // tuna
      mealLibrary[5], // pb banana
      mealLibrary[4], // egg stir
    ],
  ),
  DayMealPlan(
    day: 'Friday',
    meals: [
      mealLibrary[0], // eggs & oats
      mealLibrary[2], // muscle rice
      mealLibrary[6], // boiled eggs
      mealLibrary[4], // stir fry
    ],
  ),
  DayMealPlan(
    day: 'Saturday',
    meals: [
      mealLibrary[1], // shake
      mealLibrary[3], // tuna plate
      mealLibrary[5], // pb banana
      mealLibrary[2], // rice bowl (extra)
    ],
  ),
  DayMealPlan(
    day: 'Sunday',
    meals: [
      mealLibrary[0], // big breakfast
      mealLibrary[2], // rice bowl
      mealLibrary[6], // boiled eggs
      mealLibrary[4], // stir fry
    ],
  ),
];

// Nutrition science principles
final List<Map<String, String>> nutritionPrinciples = [
  {
    'title': 'Caloric Surplus',
    'emoji': '📈',
    'description':
        'To build muscle, you must eat MORE calories than you burn. For lean men, '
            'aim for 300–500 calories above maintenance daily. This surplus provides '
            'energy and building blocks for new muscle tissue.',
    'tip': 'Aim for ~40 calories per kg of bodyweight to start.',
  },
  {
    'title': 'Protein Priority',
    'emoji': '🥩',
    'description':
        'Muscle is made of protein. You need 1.6–2.2g of protein per kg of bodyweight daily '
            'to maximize muscle protein synthesis (MPS). Spread intake across 3–5 meals.',
    'tip': 'For a 65kg man: target 104–143g protein/day.',
  },
  {
    'title': 'Carbohydrates = Fuel',
    'emoji': '⚡',
    'description':
        'Carbs replenish muscle glycogen — your workout fuel. Low carbs = low energy = bad workouts = '
            'no muscle growth. Rice, oats, and beans are affordable, high-quality carb sources.',
    'tip': 'Eat your largest carb meal before or after training.',
  },
  {
    'title': 'Meal Timing',
    'emoji': '⏰',
    'description':
        'While total daily intake matters most, eating protein every 3–5 hours keeps MPS elevated. '
            'Have a protein source within 2 hours post-workout to maximize recovery.',
    'tip': 'Don\'t skip breakfast — it breaks your overnight fast.',
  },
  {
    'title': 'Sleep & Recovery',
    'emoji': '😴',
    'description':
        'Growth hormone peaks during deep sleep. 7–9 hours of sleep isn\'t optional — '
            'it\'s when most muscle growth happens. Poor sleep makes recovery harder.',
    'tip': 'Eat a slow protein (peanut butter, eggs) before bed.',
  },
];
