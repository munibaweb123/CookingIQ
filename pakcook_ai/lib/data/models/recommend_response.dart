import 'dish_recommendation.dart';

class RecommendResponse {
  final List<DishRecommendation> recommendations;

  RecommendResponse({required this.recommendations});

  factory RecommendResponse.fromJson(Map<String, dynamic> json) {
    return RecommendResponse(
      recommendations: (json['recommendations'] as List? ?? [])
          .map((e) => DishRecommendation.fromJson(e))
          .toList(),
    );
  }
}
