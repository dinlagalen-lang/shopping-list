import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../models/shopping_item.dart';
import '../models/shopping_list.dart';
import '../providers/app_providers.dart';
import '../widgets/item_form_sheet.dart';

class ListDetailScreen extends ConsumerStatefulWidget {
  const ListDetailScreen({required this.listId, super.key});

  final String listId;

  @override
  ConsumerState<ListDetailScreen> createState() => _ListDetailScreenState();
}

class _ListDetailScreenState extends ConsumerState<ListDetailScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _showBought = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openItemForm({ShoppingItem? item}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => ItemFormSheet(
        item: item,
        onSave: (savedItem) {
          final notifier = ref.read(shoppingListsProvider.notifier);
          if (item == null) {
            notifier.addItem(widget.listId, savedItem);
          } else {
            notifier.updateItem(widget.listId, savedItem);
          }
        },
      ),
    );
  }

  Future<void> _deleteItem(ShoppingItem item) async {
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(shoppingListsProvider.notifier);
    await notifier.deleteItem(widget.listId, item.id);
    if (!mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.name} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => notifier.addItem(widget.listId, item),
          ),
        ),
      );
  }

  List<ShoppingItem> _visibleItems(ShoppingList list) {
    final query = _query.trim().toLowerCase();
    return list.items.where((item) {
      final matchesBought = _showBought || !item.isBought;
      final matchesSearch = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.note.toLowerCase().contains(query);
      return matchesBought && matchesSearch;
    }).toList();
  }

  Future<void> _shareList(ShoppingList list) async {
    final lines = <String>[list.name, ''];
    for (final category in ShoppingCategory.values) {
      final items =
          list.items.where((item) => item.category == category).toList();
      if (items.isEmpty) continue;

      lines
        ..add('${category.label}:')
        ..addAll(
          items.map((item) {
            final checked = item.isBought ? 'x' : ' ';
            final note = item.note.isEmpty ? '' : ' — ${item.note}';
            return '[$checked] ${item.quantity} ${item.unit} ${item.name}$note';
          }),
        )
        ..add('');
    }

    await SharePlus.instance.share(
      ShareParams(
        text: lines.join('\n').trimRight(),
        subject: list.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lists = ref.watch(shoppingListsProvider);
    final list = lists.where((entry) => entry.id == widget.listId).firstOrNull;
    if (list == null) {
      return const Scaffold(
        body: Center(child: Text('This list no longer exists.')),
      );
    }

    final visibleItems = _visibleItems(list);
    final groupedItems = <ShoppingCategory, List<ShoppingItem>>{
      for (final category in ShoppingCategory.values)
        category:
            visibleItems.where((item) => item.category == category).toList(),
    }..removeWhere((_, items) => items.isEmpty);

    return Scaffold(
      appBar: AppBar(
        title: Text(list.name),
        actions: [
          IconButton(
            tooltip: 'Share list',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _shareList(list),
          ),
          IconButton(
            tooltip: _showBought ? 'Hide bought items' : 'Show bought items',
            icon: Icon(
              _showBought
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            onPressed: () => setState(() => _showBought = !_showBought),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Search items',
              leading: const Icon(Icons.search),
              trailing: [
                if (_query.isNotEmpty)
                  IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close),
                  ),
              ],
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: groupedItems.isEmpty
                ? Center(
                    child: Text(
                      list.items.isEmpty
                          ? 'Add your first item'
                          : 'No matching items',
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    children: [
                      for (final entry in groupedItems.entries)
                        _CategorySection(
                          category: entry.key,
                          items: entry.value,
                          onToggle: (item) => ref
                              .read(shoppingListsProvider.notifier)
                              .toggleBought(list.id, item.id),
                          onEdit: (item) => _openItemForm(item: item),
                          onDelete: _deleteItem,
                          canReorder: _query.trim().isEmpty && _showBought,
                          onReorder: (category, oldIndex, newIndex) => ref
                              .read(shoppingListsProvider.notifier)
                              .reorderItems(
                                list.id,
                                category,
                                oldIndex,
                                newIndex,
                              ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openItemForm,
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.category,
    required this.items,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.canReorder,
    required this.onReorder,
  });

  final ShoppingCategory category;
  final List<ShoppingItem> items;
  final ValueChanged<ShoppingItem> onToggle;
  final ValueChanged<ShoppingItem> onEdit;
  final ValueChanged<ShoppingItem> onDelete;
  final bool canReorder;
  final void Function(
    ShoppingCategory category,
    int oldIndex,
    int newIndex,
  ) onReorder;

  Widget _itemRow(
    BuildContext context,
    ShoppingItem item,
    int index,
  ) {
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Theme.of(context).colorScheme.error,
        child: Icon(
          Icons.delete_outline,
          color: Theme.of(context).colorScheme.onError,
        ),
      ),
      onDismissed: (_) => onDelete(item),
      child: ListTile(
        minLeadingWidth: 40,
        leading: Checkbox(
          value: item.isBought,
          onChanged: (_) => onToggle(item),
        ),
        title: Text(
          '${item.name}  ·  ${item.quantity} ${item.unit}',
          style: item.isBought
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                )
              : null,
        ),
        subtitle: item.note.isEmpty ? null : Text(item.note),
        onTap: () => onToggle(item),
        onLongPress: () => onEdit(item),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Edit ${item.name}',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => onEdit(item),
            ),
            if (canReorder)
              Tooltip(
                message: 'Reorder ${item.name}',
                child: ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(Icons.drag_handle),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(
              '${category.label} (${items.length})',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          if (canReorder)
            ReorderableListView(
              buildDefaultDragHandles: false,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onReorderItem: (oldIndex, newIndex) =>
                  onReorder(category, oldIndex, newIndex),
              children: [
                for (var index = 0; index < items.length; index++)
                  _itemRow(context, items[index], index),
              ],
            )
          else
            for (var index = 0; index < items.length; index++)
              _itemRow(context, items[index], index),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
