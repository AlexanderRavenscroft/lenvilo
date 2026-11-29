import 'package:admin/features/promo_codes/widgets/promo_code_editor.dart';
import 'package:admin/widgets/catalog_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Coupon;

void main() {
  testWidgets('requires replacing an unavailable promo-code product', (
    tester,
  ) async {
    final savedCoupons = <Coupon>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PromoCodeEditor(
            coupon: const Coupon(
              code: 'spring-sale',
              productId: 12,
              discountPercentage: 25,
            ),
            products: const {21: 'Trail boots', 22: 'Rain boots'},
            saving: false,
            removing: false,
            onSave: savedCoupons.add,
            onCancel: () {},
            onRemove: null,
          ),
        ),
      ),
    );
    final save = find.widgetWithText(FilledButton, 'Save changes');
    final code = find.descendant(
      of: find.widgetWithText(CatalogField, 'Code'),
      matching: find.byType(TextFormField),
    );

    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Choose a product.'), findsOneWidget);
    expect(savedCoupons, isEmpty);

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rain boots').last);
    await tester.pumpAndSettle();
    await tester.enterText(code, '  SUMMER_25  ');
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(savedCoupons, hasLength(1));
    expect(savedCoupons.single.productId, 22);
    expect(savedCoupons.single.code, 'summer_25');
    expect(savedCoupons.single.discountPercentage, 25);
  });
}
