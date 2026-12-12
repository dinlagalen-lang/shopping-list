

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'providers/app_providers.dart';
import 'repositories/shopping_list_repository.dart';
import 'screens/lists_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final listsBox = await Hive.openBox<dynamic>('shopping_lists');
  final settingsBox = await Hive.openBox<dynamic>('settings');

  runApp(
    ProviderScope(
      overrides: [
        shoppingListRepositoryProvider.overrideWithValue(
          ShoppingListRepository(listsBox),
        ),
        settingsBoxProvider.overrideWithValue(settingsBox),
      ],
      child: const ShoppingListApp(),
    ),
  );
}

class ShoppingListApp extends ConsumerWidget {
  const ShoppingListApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Shopping List',
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF287A53),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          border: OutlineInputBorder(),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF78D7A5),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const ListsScreen(),
    );
  }
}
