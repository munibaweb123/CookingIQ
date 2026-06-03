import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants/app_strings.dart';

class LanguageNotifier extends Notifier<String> {
  late Box _prefsBox;

  @override
  String build() {
    _prefsBox = Hive.box('user_prefs');
    // Default to roman_urdu
    return _prefsBox.get('detected_language', defaultValue: 'roman_urdu');
  }

  void setLanguage(String language) {
    state = language;
    _prefsBox.put('detected_language', language);
  }

  String getString(String key) {
    return AppStrings.get(key, state);
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, String>(() {
  return LanguageNotifier();
});
