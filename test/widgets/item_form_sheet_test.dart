import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/models/shopping_item.dart';
import 'package:shopping_list/widgets/item_form_sheet.dart';

void main() {
  testWidgets('requires a name and quantity of at least one', (tester) async {
    ShoppingItem? savedItem;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ItemFormSheet(onSave: (item) => savedItem = item),
        ),
      ),
    );

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('Enter an item name'), findsOneWidget);
    expect(savedItem, isNull);

    await tester.enterText(find.byType(TextFormField).first, 'Milk');
    await tester.enterText(find.byType(TextFormField).at(1), '0');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('Enter at least 1'), findsOneWidget);
    expect(savedItem, isNull);
  });

  testWidgets('saves a valid item with its selected category', (tester) async {
    ShoppingItem? savedItem;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ItemFormSheet(onSave: (item) => savedItem = item),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, 'Oat milk');
    await tester.tap(find.text('Other').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dairy').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(savedItem?.name, 'Oat milk');
    expect(savedItem?.quantity, 1);
    expect(savedItem?.category, ShoppingCategory.dairy);
  });
}
