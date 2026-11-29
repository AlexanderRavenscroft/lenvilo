import 'package:admin/features/products/widgets/product_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart'
    show Brand, Category, Product;

void main() {
  testWidgets('combines search and category with the low-stock range', (
    tester,
  ) async {
    const footwear = Category(id: 1, name: 'Footwear');
    const accessories = Category(id: 2, name: 'Accessories');
    final products = [
      _product(1, 'Trail boots', footwear, 5),
      _product(2, 'Rain boots', footwear, 6),
      _product(3, 'Winter boots', footwear, 0),
      _product(4, 'Boot laces', accessories, 2),
      _product(5, 'Trail sandals', footwear, 2),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProductList(
            products: products,
            categories: const [footwear, accessories],
            selectedId: null,
            onSelect: null,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '  BOOT  ');
    await tester.pump();
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Footwear').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('All stock'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Low stock').last);
    await tester.pumpAndSettle();

    expect(find.text('Trail boots'), findsOneWidget);
    expect(find.text('Rain boots'), findsNothing);
    expect(find.text('Winter boots'), findsNothing);
    expect(find.text('Boot laces'), findsNothing);
    expect(find.text('Trail sandals'), findsNothing);
  });
}

Product _product(int id, String name, Category category, int stockQuantity) =>
    Product(
      id: id,
      createdAt: DateTime.utc(2025),
      name: name,
      description: '',
      brand: const Brand(id: 1, name: 'Trail Goods', isVerified: true),
      imageUrls: const [],
      category: category,
      stockQuantity: stockQuantity,
      priceMinor: 2500,
    );
