import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/models/pantry_item.dart';

class PantryNotifier extends Notifier<List<PantryItem>> {
  late Box _pantryBox;

  @override
  List<PantryItem> build() {
    _pantryBox = Hive.box('pantry_cache');
    return _loadFromHive();
  }

  List<PantryItem> _loadFromHive() {
    final List<dynamic>? cachedData = _pantryBox.get('items');
    if (cachedData == null) return [];
    
    return cachedData.map((e) {
      if (e is Map) {
        return PantryItem.fromJson(Map<String, dynamic>.from(e));
      } else if (e is String) {
        return PantryItem.fromJson(jsonDecode(e));
      }
      return PantryItem(name: '', category: 'Unknown');
    }).where((item) => item.name.isNotEmpty).toList();
  }

  void _saveToHive(List<PantryItem> items) {
    final List<String> encodedList = items.map((e) => jsonEncode(e.toJson())).toList();
    _pantryBox.put('items', encodedList);
  }

  void addIngredient(PantryItem item) {
    if (!state.any((e) => e.name.toLowerCase() == item.name.toLowerCase())) {
      state = [...state, item];
      _saveToHive(state);
    }
  }

  void removeIngredient(PantryItem item) {
    state = state.where((e) => e.name != item.name).toList();
    _saveToHive(state);
  }

  void clearPantry() {
    state = [];
    _saveToHive(state);
  }
}

final pantryProvider = NotifierProvider<PantryNotifier, List<PantryItem>>(() {
  return PantryNotifier();
});
