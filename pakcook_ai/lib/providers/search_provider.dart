import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/search_response.dart';
import '../data/services/api_service.dart';

class SearchNotifier extends AutoDisposeAsyncNotifier<SearchResponse?> {
  @override
  FutureOr<SearchResponse?> build() {
    return null;
  }

  Future<void> search(String query) async {
    if (query.isEmpty) {
      state = const AsyncValue.data(null);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final apiService = ApiService();
      final response = await apiService.searchRecipes(query);
      state = AsyncValue.data(response);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final searchProvider = AutoDisposeAsyncNotifierProvider<SearchNotifier, SearchResponse?>(() {
  return SearchNotifier();
});