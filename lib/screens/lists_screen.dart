import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/shopping_list.dart';
import '../providers/app_providers.dart';
import 'list_detail_screen.dart';
import 'settings_screen.dart';

class ListsScreen extends ConsumerWidget {
  const ListsScreen({super.key});

  Future<String?> _askForName(
    BuildContext context, {
    String initialValue = '',
  }) async {
    final controller = TextEditingController(text: initialValue);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(initialValue.isEmpty ? 'New list' : 'Rename list'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'List name'),
          onSubmitted: (value) => Navigator.pop(context, value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<void> _createList(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final name = await _askForName(context);
    if (name != null && name.isNotEmpty) {
      await ref.read(shoppingListsProvider.notifier).addList(name);
    }
  }

  Future<void> _manageList(
    BuildContext context,
    WidgetRef ref,
    ShoppingList list,
  ) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Rename list'),
              onTap: () => Navigator.pop(context, 'rename'),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: const Text('Delete list'),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    final notifier = ref.read(shoppingListsProvider.notifier);
    if (action == 'rename' && context.mounted) {
      final name = await _askForName(context, initialValue: list.name);
      if (name != null && name.isNotEmpty) {
        await notifier.renameList(list.id, name);
      }
    } else if (action == 'delete') {
      await notifier.deleteList(list.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(shoppingListsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping lists'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const SettingsScreen(),
              ),
            ),
          ),
        ],
      ),
      body: lists.isEmpty
          ? const _EmptyLists()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: lists.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final list = lists[index];
                final total = list.items.length;
                final progress =
                    total == 0 ? 0.0 : list.boughtCount / total;
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                    title: Text(
                      list.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${list.boughtCount} of $total items bought'),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(value: progress),
                        ],
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: 'List options',
                      icon: const Icon(Icons.more_vert),
                      onPressed: () => _manageList(context, ref, list),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ListDetailScreen(listId: list.id),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createList(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New list'),
      ),
    );
  }
}

class _EmptyLists extends StatelessWidget {
  const _EmptyLists();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_basket_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'No shopping lists yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text('Create a list to start planning your shopping.'),
          ],
        ),
      ),
    );
  }
}
