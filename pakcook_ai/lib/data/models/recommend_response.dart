import 'dish_recommendation.dart';

class RecommendResponse {
  final List<DishRecommendation> recommendations;
  final List<String> reasoningTrace;

  RecommendResponse({
    required this.recommendations,
    required this.reasoningTrace,
  });

  factory RecommendResponse.fromJson(Map<String, dynamic> json) {
    return RecommendResponse(
      recommendations: (json['recommendations']?['recommendations'] as List? ?? [])
          .map((e) => DishRecommendation.fromJson(e))
          .toList(),
      reasoningTrace: List<String>.from(json['reasoning_trace'] ?? []),
    );
  }
}
