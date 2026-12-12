import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/models/shopping_item.dart';
import 'package:shopping_list/models/shopping_list.dart';

void main() {
  test('shopping list round-trips items through map storage', () {
    const list = ShoppingList(
      id: 'list-1',
      name: 'Weekly Groceries',
      items: [
        ShoppingItem(
          id: 'item-1',
          name: 'Apples',
          quantity: 3,
          unit: 'pcs',
          category: ShoppingCategory.produce,
          note: 'Green',
          isBought: true,
        ),
      ],
    );

    final restored = ShoppingList.fromMap(list.toMap());

    expect(restored.name, 'Weekly Groceries');
    expect(restored.boughtCount, 1);
    expect(restored.items.single.category, ShoppingCategory.produce);
    expect(restored.items.single.note, 'Green');
  });
}
