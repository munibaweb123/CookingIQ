class Phase2Response {
  final ChefGuide chefGuide;
  final ShoppingPlan shoppingPlan;

  Phase2Response({
    required this.chefGuide,
    required this.shoppingPlan,
  });

  factory Phase2Response.fromJson(Map<String, dynamic> json) {
    return Phase2Response(
      chefGuide: ChefGuide.fromJson(json['chef_guide'] ?? {}),
      shoppingPlan: ShoppingPlan.fromJson(json['shopping_plan'] ?? {}),
    );
  }
}

class ChefGuide {
  final String proTechnique;
  final Map<String, dynamic> spiceRatios;
  final List<String> commonMistakes;
  final List<StepInstruction> steps;

  ChefGuide({
    required this.proTechnique,
    required this.spiceRatios,
    required this.commonMistakes,
    required this.steps,
  });

  factory ChefGuide.fromJson(Map<String, dynamic> json) {
    return ChefGuide(
      proTechnique: json['pro_technique'] ?? '',
      spiceRatios: json['spice_ratios'] ?? {},
      commonMistakes: List<String>.from(json['common_mistakes'] ?? []),
      steps: (json['steps'] as List? ?? [])
          .map((e) => StepInstruction.fromJson(e))
          .toList(),
    );
  }
}

class StepInstruction {
  final String title;
  final String instruction;
  final int durationMinutes;

  StepInstruction({
    required this.title,
    required this.instruction,
    required this.durationMinutes,
  });

  factory StepInstruction.fromJson(Map<String, dynamic> json) {
    return StepInstruction(
      title: json['title'] ?? '',
      instruction: json['instruction'] ?? '',
      durationMinutes: json['duration_minutes'] ?? 0,
    );
  }
}

class ShoppingPlan {
  final List<ShoppingItem> essential;
  final List<ShoppingItem> optional;
  final int estimatedTotalPkr;
  final bool possibleWithoutShopping;

  ShoppingPlan({
    required this.essential,
    required this.optional,
    required this.estimatedTotalPkr,
    required this.possibleWithoutShopping,
  });

  factory ShoppingPlan.fromJson(Map<String, dynamic> json) {
    return ShoppingPlan(
      essential: (json['essential'] as List? ?? []).map((e) => ShoppingItem.fromJson(e)).toList(),
      optional: (json['optional'] as List? ?? []).map((e) => ShoppingItem.fromJson(e)).toList(),
      estimatedTotalPkr: json['estimated_total_pkr'] ?? 0,
      possibleWithoutShopping: json['possible_without_shopping'] ?? false,
    );
  }
}

class ShoppingItem {
  final String name;
  final String category;
  final String estimatedPricePkr;

  ShoppingItem({
    required this.name,
    required this.category,
    required this.estimatedPricePkr,
  });

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      estimatedPricePkr: json['estimated_price_pkr']?.toString() ?? '',
    );
  }
}