import 'package:admin/features/products/product_draft.dart';
import 'package:admin/features/products/widgets/product_editor.dart';
import 'package:admin/widgets/catalog_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart'
    show Brand, Category, Product;

void main() {
  testWidgets('rejects price overflow and saves a corrected price in cents', (
    tester,
  ) async {
    const category = Category(id: 1, name: 'Footwear');
    const brand = Brand(id: 2, name: 'Trail Goods', isVerified: true);
    final drafts = <ProductDraft>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProductEditor(
              product: Product(
                id: 1,
                createdAt: DateTime.utc(2025),
                name: 'Trail boots',
                description: 'Hiking footwear',
                brand: brand,
                imageUrls: const [],
                category: category,
                stockQuantity: 5,
                priceMinor: 2500,
              ),
              categories: const [category],
              brands: const [brand],
              saving: false,
              removing: false,
              onSave: drafts.add,
              onCancel: () {},
              onRemove: null,
            ),
          ),
        ),
      ),
    );
    final price = find.descendant(
      of: find.widgetWithText(CatalogField, 'Price (USD)'),
      matching: find.byType(TextFormField),
    );
    final save = find.widgetWithText(FilledButton, 'Save changes');

    await tester.enterText(price, '21474836.48');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid USD amount.'), findsOneWidget);
    expect(drafts, isEmpty);

    await tester.ensureVisible(price);
    await tester.enterText(price, ' 19.9 ');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(drafts, hasLength(1));
    expect(drafts.single.priceMinor, 1990);
    expect(drafts.single.originalPriceMinor, isNull);
  });
}
