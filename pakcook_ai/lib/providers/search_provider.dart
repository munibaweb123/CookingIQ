import 'package:flutter_riverpod/flutter_riverpod.dart';

class SearchNotifier extends Notifier<String> {
  @override
  String build() {
    return "";
  }

  void search(String query) {
    state = query;
  }
}

final searchProvider = NotifierProvider<SearchNotifier, String>(() {
  return SearchNotifier();
});