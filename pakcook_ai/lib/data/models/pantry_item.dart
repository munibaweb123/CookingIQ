class PantryItem {
  final String name;
  final String category;

  PantryItem({required this.name, required this.category});

  factory PantryItem.fromJson(Map<String, dynamic> json) {
    return PantryItem(
      name: json['name'] as String,
      category: json['category'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
    };
  }
}
