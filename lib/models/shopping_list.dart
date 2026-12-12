import 'shopping_item.dart';

class ShoppingList {
  const ShoppingList({
    required this.id,
    required this.name,
    this.items = const [],
  });

  final String id;
  final String name;
  final List<ShoppingItem> items;

  int get boughtCount => items.where((item) => item.isBought).length;

  ShoppingList copyWith({
    String? name,
    List<ShoppingItem>? items,
  }) {
    return ShoppingList(
      id: id,
      name: name ?? this.name,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'items': items.map((item) => item.toMap()).toList(),
      };

  factory ShoppingList.fromMap(Map<dynamic, dynamic> map) {
    final storedItems = map['items'] as List<dynamic>? ?? const [];
    return ShoppingList(
      id: map['id'] as String,
      name: map['name'] as String,
      items: storedItems
          .map((item) => ShoppingItem.fromMap(item as Map<dynamic, dynamic>))
          .toList(),
    );
  }
}
