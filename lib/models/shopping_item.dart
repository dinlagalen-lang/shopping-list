enum ShoppingCategory {
  produce('Produce'),
  dairy('Dairy'),
  meat('Meat'),
  pantry('Pantry'),
  household('Household'),
  other('Other');

  const ShoppingCategory(this.label);

  final String label;

  static ShoppingCategory fromName(String? name) {
    return ShoppingCategory.values.firstWhere(
      (category) => category.name == name,
      orElse: () => ShoppingCategory.other,
    );
  }
}

class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.category,
    this.note = '',
    this.isBought = false,
  });

  final String id;
  final String name;
  final int quantity;
  final String unit;
  final ShoppingCategory category;
  final String note;
  final bool isBought;

  ShoppingItem copyWith({
    String? name,
    int? quantity,
    String? unit,
    ShoppingCategory? category,
    String? note,
    bool? isBought,
  }) {
    return ShoppingItem(
      id: id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      category: category ?? this.category,
      note: note ?? this.note,
      isBought: isBought ?? this.isBought,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'category': category.name,
        'note': note,
        'isBought': isBought,
      };

  factory ShoppingItem.fromMap(Map<dynamic, dynamic> map) {
    return ShoppingItem(
      id: map['id'] as String,
      name: map['name'] as String,
      quantity: map['quantity'] as int? ?? 1,
      unit: map['unit'] as String? ?? 'pcs',
      category: ShoppingCategory.fromName(map['category'] as String?),
      note: map['note'] as String? ?? '',
      isBought: map['isBought'] as bool? ?? false,
    );
  }
}
