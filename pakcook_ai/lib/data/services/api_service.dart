import 'package:dio/dio.dart';
import '../models/recommend_response.dart';
import '../models/phase2_response.dart';
import '../models/search_response.dart';
import '../../core/constants/api_constants.dart';

class ApiService {
  final Dio _dio;

  ApiService()
      : _dio = Dio(BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ));

  Future<RecommendResponse> getRecommendations(List<String> ingredients, String language) async {
    try {
      final inputText = ingredients.join(', ');
      final response = await _dio.post(ApiConstants.recommendEndpoint, data: {
        'input_text': inputText,
        'user_id': 'demo_user', // Provide a required dummy user id
      });
      return RecommendResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to get recommendations: $e');
    }
  }

  Future<Phase2Response> generatePlan(String dishName, String language) async {
    try {
      final response = await _dio.post(ApiConstants.planEndpoint, data: {
        'dish_name': dishName,
        'language': language,
      });
      return Phase2Response.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to generate plan: $e');
    }
  }

  Future<SearchResponse> searchRecipes(String query) async {
    try {
      final response = await _dio.post(ApiConstants.searchEndpoint, data: {
        'query': query,
      });
      return SearchResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to search recipes: $e');
    }
  }
}
