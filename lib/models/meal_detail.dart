class Ingredient {
  final String name;
  final String measure;

  Ingredient({required this.name, required this.measure});
}

class MealDetail {
  final String id;
  final String name;
  final String img;
  final String category;
  final String area;
  final String instructions;
  final String youtube;
  final List<Ingredient> ingredients;

  MealDetail({
    required this.id,
    required this.name,
    required this.img,
    required this.category,
    required this.area,
    required this.instructions,
    required this.youtube,
    required this.ingredients,
  });

  MealDetail.fromJson(Map<String, dynamic> data)
    : id = data['idMeal'],
      name = data['strMeal'],
      img = data['strMealThumb'],
      category = data['strCategory'] ?? '',
      area = data['strArea'] ?? data['strCountry'] ?? '',
      instructions = (data['strInstructions'] ?? '')
          .replaceAll('\r\n', '\n')
          .trim(),
      youtube = (data['strYoutube'] ?? '').trim(),
      ingredients = _readIngredients(data);

  static List<Ingredient> _readIngredients(Map<String, dynamic> data) {
    final List<Ingredient> ingredients = [];

    for (var i = 1; i <= 20; i++) {
      final String name = (data['strIngredient$i'] ?? '').trim();
      final String measure = (data['strMeasure$i'] ?? '').trim();

      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, measure: measure));
      }
    }

    return ingredients;
  }
}
