import 'package:flutter_riverpod/flutter_riverpod.dart';

class PlanNotifier extends Notifier<String> {
  @override
  String build() {
    return "";
  }
}

final planProvider = NotifierProvider<PlanNotifier, String>(() {
  return PlanNotifier();
});