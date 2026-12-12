# Shopping List

A local-first shopping list app built with Flutter, Riverpod, and Hive. It supports multiple lists, categorized items, search, bought-item filtering, swipe-to-delete with undo, list progress, a persisted light/dark theme, category-local drag-and-drop reordering, and plain-text sharing through the system share sheet.

## Requirements

- Flutter stable 3.38.1 or later (with Dart 3.10 or later)
- An Android, iOS, web, or desktop target configured for Flutter

On Windows, enable Developer Mode if Flutter reports that building plugins
requires symlink support.

## Setup and run

```sh
flutter pub get
flutter run
```

Run the automated tests with:

```sh
flutter test
```

Shopping lists and theme preferences are stored locally in Hive boxes. No account or network connection is required.

## Structure

```text
lib/
  main.dart
  models/
    shopping_item.dart
    shopping_list.dart
  providers/
    app_providers.dart
  repositories/
    shopping_list_repository.dart
  screens/
    list_detail_screen.dart
    lists_screen.dart
    settings_screen.dart
  widgets/
    item_form_sheet.dart
test/
  models/
    shopping_item_test.dart
  providers/
    shopping_lists_test.dart
  widgets/
    item_form_sheet_test.dart
```

Riverpod owns app state; the repository isolates Hive persistence. Hive stores plain maps, avoiding generated adapters and keeping model serialization explicit.
