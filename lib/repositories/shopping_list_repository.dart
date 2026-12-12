import 'package:hive/hive.dart';

import '../models/shopping_list.dart';

class ShoppingListRepository {
  ShoppingListRepository(this._box);

  final Box<dynamic> _box;

  List<ShoppingList> getAll() {
    return _box.values
        .map((value) => ShoppingList.fromMap(value as Map<dynamic, dynamic>))
        .toList();
  }

  Future<void> saveAll(List<ShoppingList> lists) async {
    final values = <String, Map<String, dynamic>>{
      for (final list in lists) list.id: list.toMap(),
    };
    await _box.clear();
    await _box.putAll(values);
  }
}
