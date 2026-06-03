import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/recommend_response.dart';
import '../data/services/api_service.dart';
import 'language_provider.dart';

enum RecipeStateStatus { idle, loading, success, error }

class RecipeState {
  final RecipeStateStatus status;
  final RecommendResponse? response;
  final String? errorMessage;

  RecipeState({
    this.status = RecipeStateStatus.idle,
    this.response,
    this.errorMessage,
  });

  RecipeState copyWith({
    RecipeStateStatus? status,
    RecommendResponse? response,
    String? errorMessage,
  }) {
    return RecipeState(
      status: status ?? this.status,
      response: response ?? this.response,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class RecipeNotifier extends Notifier<RecipeState> {
  final ApiService _apiService = ApiService();

  @override
  RecipeState build() {
    return RecipeState();
  }

  Future<void> getRecommendations(String userInput) async {
    state = state.copyWith(status: RecipeStateStatus.loading, errorMessage: null);
    
    try {
      final language = ref.read(languageProvider);
      final response = await _apiService.getRecommendations([userInput], language);
      state = state.copyWith(status: RecipeStateStatus.success, response: response);
    } catch (e) {
      final errorMsg = ref.read(languageProvider.notifier).getString('error_network');
      state = state.copyWith(status: RecipeStateStatus.error, errorMessage: errorMsg);
    }
  }
}

final recipeProvider = NotifierProvider<RecipeNotifier, RecipeState>(() {
  return RecipeNotifier();
});
