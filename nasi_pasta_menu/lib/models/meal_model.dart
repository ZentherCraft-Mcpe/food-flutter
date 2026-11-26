
class Meal {
  final String id;
  final String name;
  final String category;
  final String area;
  final String image;
  final String instructions;
  final List<String> ingredients;

  Meal({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.image,
    required this.instructions,
    required this.ingredients,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    List<String> bahan = [];

    for (int i = 1; i <= 20; i++) {
      String? ingredient = json['strIngredient$i'];

      if (ingredient != null && ingredient.trim().isNotEmpty) {
        bahan.add(ingredient);
      }
    }

    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? '',
      category: json['strCategory']?.toString() ?? '',
      area: json['strArea']?.toString() ?? 'Tidak diketahui',
      image: json['strMealThumb']?.toString() ?? '',
      instructions: json['strInstructions']?.toString() ?? '',
      ingredients: bahan,
    );
  }
}
