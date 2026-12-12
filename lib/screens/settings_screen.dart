import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _clearBought(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear bought items?'),
        content: const Text('Bought items will be removed from every list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear items'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(shoppingListsProvider.notifier).clearBoughtItems();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark theme'),
            subtitle: const Text('Use a dark color scheme'),
            secondary: const Icon(Icons.dark_mode_outlined),
            value: isDark,
            onChanged: (value) =>
                ref.read(themeModeProvider.notifier).setDarkMode(value),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.cleaning_services_outlined),
            title: const Text('Clear all bought items'),
            subtitle: const Text('Remove bought items from every list'),
            onTap: () => _clearBought(context, ref),
          ),
        ],
      ),
    );
  }
}
