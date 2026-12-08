class RecipeMedia {
  const RecipeMedia(this.fileName, {required this.video});
  final String fileName;
  final bool video;
  Map<String, dynamic> toJson() => {'file': fileName, 'video': video};
  factory RecipeMedia.fromJson(Map<String, dynamic> json) =>
      RecipeMedia(json['file'], video: json['video'] == true);
}

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.category,
    required this.minutes,
    required this.serves,
    required this.intro,
    required this.ingredients,
    required this.steps,
    this.photo,
    this.media = const [],
  });
  final String id, name, category, intro;
  final int minutes, serves;
  final String? photo;
  final List<RecipeMedia> media;
  bool get personal => id.startsWith("own-");
  final List<String> ingredients, steps;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'minutes': minutes,
    'serves': serves,
    'intro': intro,
    'ingredients': ingredients,
    'steps': steps,
    'photo': photo,
    'media': media.map((m) => m.toJson()).toList(),
  };
  factory Recipe.fromJson(Map<String, dynamic> value) => Recipe(
    id: value['id'],
    name: value['name'],
    category: value['category'],
    minutes: value['minutes'],
    serves: value['serves'],
    intro: value['intro'],
    ingredients: List<String>.from(value['ingredients']),
    steps: List<String>.from(value['steps']),
    photo: value['photo'],
    media: [for (final m in value['media'] ?? []) RecipeMedia.fromJson(m)],
  );
}

const categories = ['Breakfast', 'Main dishes', 'Soup'];
const recipeBook = [
  Recipe(
    id: 'penne',
    name: 'Penne arrabbiata',
    category: 'Main dishes',
    minutes: 25,
    serves: 2,
    photo: '52771',
    intro:
        'Sweet tomatoes, a little heat and a handful of basil. A bright Roman classic for a weeknight table.',
    ingredients: [
      '180 g penne',
      '2 tbsp olive oil',
      '3 garlic cloves',
      '½ tsp chilli flakes',
      '400 g chopped tomatoes',
      '1 handful basil',
    ],
    steps: [
      'Bring a pot of salted water to a boil. Cook the penne until just tender, saving a mug of cooking water.',
      'Warm the oil in a skillet. Slice the garlic and cook it gently with the chilli flakes until fragrant.',
      'Add the tomatoes and simmer for 12 minutes. Toss in the penne, loosen with the reserved water and finish with torn basil.',
    ],
  ),
  Recipe(
    id: 'pancakes',
    name: 'Banana pancakes',
    category: 'Breakfast',
    minutes: 20,
    serves: 2,
    photo: '52855',
    intro: 'Use a ripe banana for a sweet, soft stack with golden edges.',
    ingredients: [
      '1 ripe banana',
      '1 egg',
      '120 ml milk',
      '100 g flour',
      '1 tsp baking powder',
      '1 tbsp butter',
    ],
    steps: [
      'Mash the banana in a bowl. Beat in the egg and milk.',
      'Fold in the flour and baking powder until just combined.',
      'Melt a little butter in a pan over medium heat. Spoon in small rounds, flip when bubbles appear and cook until golden.',
    ],
  ),
  Recipe(
    id: 'soup',
    name: 'Turkish lentil soup',
    category: 'Soup',
    minutes: 35,
    serves: 4,
    photo: '52977',
    intro:
        'Red lentils and sweet carrot simmer into a silky bowl. Serve with a squeeze of lemon.',
    ingredients: [
      '200 g red lentils',
      '1 carrot',
      '1 onion',
      '1 tbsp olive oil',
      '1 tsp cumin',
      '1 litre vegetable stock',
      '1 lemon',
    ],
    steps: [
      'Rinse the lentils. Dice the onion and carrot.',
      'Soften the vegetables in olive oil, then stir in cumin and lentils.',
      'Pour in the stock and simmer for 25 minutes until tender. Blend carefully and serve with lemon wedges.',
    ],
  ),
  Recipe(
    id: 'salmon',
    name: 'Roasted fennel salmon',
    category: 'Main dishes',
    minutes: 35,
    serves: 2,
    photo: '52959',
    intro:
        'Roast fennel and tomatoes until sweet, then nestle the fish into the same tray.',
    ingredients: [
      '2 salmon fillets',
      '1 fennel bulb',
      '200 g cherry tomatoes',
      '2 tbsp olive oil',
      '1 lemon',
    ],
    steps: [
      'Heat the oven to 200°C. Slice the fennel thinly and toss with tomatoes and oil in a baking dish.',
      'Roast for 20 minutes, then place the salmon on the vegetables and add lemon slices.',
      'Return to the oven until the salmon reaches 63°C in the centre. Spoon the pan juices over the fish.',
    ],
  ),
  Recipe(
    id: 'tacos',
    name: 'Cajun fish tacos',
    category: 'Main dishes',
    minutes: 25,
    serves: 2,
    photo: '52819',
    intro:
        'Warm tortillas, crisp cabbage and spiced fish with a lime dressing.',
    ingredients: [
      '250 g white fish',
      '2 tsp Cajun seasoning',
      '1 tbsp olive oil',
      '4 tortillas',
      '1 cup sliced cabbage',
      '1 lime',
      '3 tbsp yogurt',
    ],
    steps: [
      'Coat the fish with oil and Cajun seasoning. Slice the cabbage finely.',
      'Pan-fry the fish until it reaches 63°C in the centre. Break into pieces.',
      'Warm the tortillas, stir lime juice into the yogurt and fill each tortilla with cabbage, fish and dressing.',
    ],
  ),
  Recipe(
    id: 'teriyaki',
    name: 'Teriyaki chicken rice',
    category: 'Main dishes',
    minutes: 40,
    serves: 3,
    photo: '52772',
    intro: 'A savoury rice bowl with glossy chicken, broccoli and ginger.',
    ingredients: [
      '350 g chicken breast',
      '180 g rice',
      '1 small broccoli',
      '3 tbsp soy sauce',
      '1 tbsp honey',
      '1 tsp grated ginger',
      '1 tbsp oil',
    ],
    steps: [
      'Cook the rice according to the packet. Chop the chicken and cut the broccoli into florets.',
      'Brown the chicken in oil. Add broccoli and a splash of water, cover and steam until the chicken reaches 74°C.',
      'Mix soy sauce, honey and ginger. Stir into the pan and cook until glossy. Serve over the rice.',
    ],
  ),
];
