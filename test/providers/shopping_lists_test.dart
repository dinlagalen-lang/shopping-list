import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/models/shopping_item.dart';
import 'package:shopping_list/models/shopping_list.dart';
import 'package:shopping_list/providers/app_providers.dart';
import 'package:shopping_list/repositories/shopping_list_repository.dart';

void main() {
  test('reorders items within a category and persists the new order', () async {
    final repository = _MemoryShoppingListRepository([
      const ShoppingList(
        id: 'list-1',
        name: 'Groceries',
        items: [
          ShoppingItem(
            id: 'apple',
            name: 'Apple',
            quantity: 1,
            unit: 'pcs',
            category: ShoppingCategory.produce,
          ),
          ShoppingItem(
            id: 'milk',
            name: 'Milk',
            quantity: 1,
            unit: 'bottle',
            category: ShoppingCategory.dairy,
          ),
          ShoppingItem(
            id: 'banana',
            name: 'Banana',
            quantity: 1,
            unit: 'pcs',
            category: ShoppingCategory.produce,
          ),
        ],
      ),
    ]);
    final container = ProviderContainer(
      overrides: [
        shoppingListRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(shoppingListsProvider.notifier)
        .reorderItems('list-1', ShoppingCategory.produce, 0, 1);

    final reordered = container.read(shoppingListsProvider).single.items;
    expect(
      reordered
          .where((item) => item.category == ShoppingCategory.produce)
          .map((item) => item.name),
      ['Banana', 'Apple'],
    );
    expect(repository.lists.single.items, reordered);
  });
}

class _MemoryShoppingListRepository implements ShoppingListRepository {
  _MemoryShoppingListRepository(this.lists);

  List<ShoppingList> lists;

  @override
  List<ShoppingList> getAll() => lists;

  @override
  Future<void> saveAll(List<ShoppingList> lists) async {
    this.lists = lists;
  }
}
