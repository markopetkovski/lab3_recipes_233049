class Meal {
  final String id;
  final String name;
  final String img;

  Meal({required this.id, required this.name, required this.img});

  Meal.fromJson(Map<String, dynamic> data)
    : id = data['idMeal'],
      name = data['strMeal'],
      img = data['strMealThumb'];

  Map<String, dynamic> toJson() {
    return {'idMeal': id, 'strMeal': name, 'strMealThumb': img};
  }
}
