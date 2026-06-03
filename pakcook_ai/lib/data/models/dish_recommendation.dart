class DishRecommendation {
  final String name;
  final double feasibilityScore;
  final List<String> matchedIngredients;
  final List<String> missingIngredients;
  final int cookingTimeMinutes;
  final String spiceLevel;
  final String cuisine;

  DishRecommendation({
    required this.name,
    required this.feasibilityScore,
    required this.matchedIngredients,
    required this.missingIngredients,
    required this.cookingTimeMinutes,
    required this.spiceLevel,
    required this.cuisine,
  });

  factory DishRecommendation.fromJson(Map<String, dynamic> json) {
    return DishRecommendation(
      name: json['name'] ?? '',
      feasibilityScore: (json['feasibility_score'] ?? 0).toDouble(),
      matchedIngredients: List<String>.from(json['matched_ingredients'] ?? []),
      missingIngredients: List<String>.from(json['missing_ingredients'] ?? []),
      cookingTimeMinutes: json['cooking_time_minutes'] ?? 0,
      spiceLevel: json['spice_level'] ?? 'medium',
      cuisine: json['cuisine'] ?? 'Pakistani',
    );
  }
}
