import 'dart:async';

import 'package:admin/features/categories/widgets/category_editor.dart';
import 'package:admin/widgets/admin_snackbar.dart';
import 'package:admin/widgets/catalog_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Category;

void main() {
  final saveButton = find.widgetWithText(FilledButton, 'Save changes');

  testWidgets('keeps the draft when the save cannot be confirmed', (
    tester,
  ) async {
    final response = Completer<Category>();
    final requestedNames = <String>[];
    final savedCategories = <Category>[];
    await _pumpAdminPage(
      tester,
      _categoryEditor(
        save: (name) {
          requestedNames.add(name);
          return response.future;
        },
        onSaved: savedCategories.add,
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'Hiking footwear');
    await tester.tap(saveButton);
    await tester.pump();
    expect(requestedNames, ['Hiking footwear']);
    expect(savedCategories, isEmpty);
    expect(find.text('Changes saved.'), findsNothing);

    response.completeError(StateError('The save response was lost.'));
    await tester.pump();

    expect(savedCategories, isEmpty);
    expect(find.text('Hiking footwear'), findsOneWidget);
    expect(find.text('Changes saved.'), findsNothing);
    expect(
      find.text('Could not confirm the save. Refresh before trying again.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('ignores a save response after leaving the catalog page', (
    tester,
  ) async {
    final response = Completer<Category>();
    final savedCategories = <Category>[];
    var saveRequests = 0;
    await _pumpAdminPage(
      tester,
      _categoryEditor(
        save: (_) {
          saveRequests++;
          return response.future;
        },
        onSaved: savedCategories.add,
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'Hiking footwear');
    await tester.tap(saveButton);
    expect(saveRequests, 1);
    await _pumpAdminPage(tester, const Text('Products'));

    response.complete(const Category(id: 1, name: 'Hiking footwear'));
    await tester.pump();

    expect(savedCategories, isEmpty);
    expect(find.text('Products'), findsOneWidget);
    expect(find.text('Changes saved.'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpAdminPage(WidgetTester tester, Widget page) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AdminSnackbar(child: page)),
      ),
    );

Widget _categoryEditor({
  required Future<Category> Function(String) save,
  required ValueChanged<Category> onSaved,
}) => Builder(
  builder: (context) => CategoryEditor(
    category: const Category(id: 1, name: 'Footwear'),
    saving: false,
    removing: false,
    onSave: (name) => saveCatalogItem(
      context,
      save: () => save(name),
      onSaved: onSaved,
      successMessage: 'Changes saved.',
    ),
    onCancel: () {},
    onRemove: null,
  ),
);
