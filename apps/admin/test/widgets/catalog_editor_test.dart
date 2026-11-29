import 'package:admin/widgets/catalog_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('requires explicit confirmation before removing an item', (
    tester,
  ) async {
    var removals = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CatalogEditor(
            title: 'Edit category',
            formKey: GlobalKey<FormState>(),
            saving: false,
            onSave: null,
            onCancel: () {},
            itemName: 'Footwear',
            onRemove: () => removals++,
            children: const [],
          ),
        ),
      ),
    );
    final editorRemove = find.widgetWithText(FilledButton, 'Remove');
    final dialog = find.byType(AlertDialog);

    await tester.tap(editorRemove);
    await tester.pumpAndSettle();
    expect(dialog, findsOneWidget);
    expect(removals, 0);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(removals, 0);

    await tester.tap(editorRemove);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: dialog, matching: editorRemove));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(removals, 1);
  });
}
