import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/shopping_item.dart';
import '../models/shopping_list.dart';
import '../repositories/shopping_list_repository.dart';

final shoppingListRepositoryProvider = Provider<ShoppingListRepository>((ref) {
  throw UnimplementedError('Provide a ShoppingListRepository.');
});

final settingsBoxProvider = Provider<Box<dynamic>>((ref) {
  throw UnimplementedError('Provide the settings Hive box.');
});

final shoppingListsProvider =
    NotifierProvider<ShoppingListsNotifier, List<ShoppingList>>(
  ShoppingListsNotifier.new,
);

class ShoppingListsNotifier extends Notifier<List<ShoppingList>> {
  static const _uuid = Uuid();

  ShoppingListRepository get _repository =>
      ref.read(shoppingListRepositoryProvider);

  @override
  List<ShoppingList> build() => _repository.getAll();

  Future<void> addList(String name) async {
    final updated = [
      ...state,
      ShoppingList(id: _uuid.v4(), name: name.trim()),
    ];
    await _save(updated);
  }

  Future<void> renameList(String listId, String name) async {
    await _updateList(
      listId,
      (list) => list.copyWith(name: name.trim()),
    );
  }

  Future<void> deleteList(String listId) async {
    await _save(state.where((list) => list.id != listId).toList());
  }

  Future<void> addItem(String listId, ShoppingItem item) async {
    await _updateList(
      listId,
      (list) => list.copyWith(items: [...list.items, item]),
    );
  }

  Future<void> updateItem(String listId, ShoppingItem item) async {
    await _updateList(
      listId,
      (list) => list.copyWith(
        items: [
          for (final current in list.items)
            if (current.id == item.id) item else current,
        ],
      ),
    );
  }

  Future<void> toggleBought(String listId, String itemId) async {
    await _updateList(
      listId,
      (list) => list.copyWith(
        items: [
          for (final item in list.items)
            if (item.id == itemId)
              item.copyWith(isBought: !item.isBought)
            else
              item,
        ],
      ),
    );
  }

  Future<void> deleteItem(String listId, String itemId) async {
    await _updateList(
      listId,
      (list) => list.copyWith(
        items: list.items.where((item) => item.id != itemId).toList(),
      ),
    );
  }

  Future<void> reorderItems(
    String listId,
    ShoppingCategory category,
    int oldIndex,
    int newIndex,
  ) async {
    await _updateList(listId, (list) {
      final categoryItems =
          list.items.where((item) => item.category == category).toList();
      if (oldIndex < 0 ||
          oldIndex >= categoryItems.length ||
          newIndex < 0 ||
          newIndex >= categoryItems.length) {
        return list;
      }

      if (newIndex == oldIndex) return list;

      final reordered = [...categoryItems];
      final movedItem = reordered.removeAt(oldIndex);
      reordered.insert(newIndex, movedItem);
      var categoryIndex = 0;
      return list.copyWith(
        items: [
          for (final item in list.items)
            if (item.category == category) reordered[categoryIndex++] else item,
        ],
      );
    });
  }

  Future<void> clearBoughtItems() async {
    await _save([
      for (final list in state)
        list.copyWith(
          items: list.items.where((item) => !item.isBought).toList(),
        ),
    ]);
  }

  Future<void> _updateList(
    String listId,
    ShoppingList Function(ShoppingList) update,
  ) async {
    await _save([
      for (final list in state)
        if (list.id == listId) update(list) else list,
    ]);
  }

  Future<void> _save(List<ShoppingList> updated) async {
    await _repository.saveAll(updated);
    state = updated;
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, bool>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<bool> {
  static const _darkModeKey = 'darkMode';

  @override
  bool build() {
    return ref.read(settingsBoxProvider).get(_darkModeKey, defaultValue: false)
        as bool;
  }

  Future<void> setDarkMode(bool enabled) async {
    await ref.read(settingsBoxProvider).put(_darkModeKey, enabled);
    state = enabled;
  }
}
