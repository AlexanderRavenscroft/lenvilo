import 'package:flutter_test/flutter_test.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Coupon;
import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/cart/domain/checkout_totals.dart';

import '../../support/shop_fixtures.dart';

void main() {
  group('CheckoutTotals', () {
    test('multiplies prices by quantity and sums all cart lines', () {
      final totals = CheckoutTotals.fromItems([fullPriceItem, otherItem]);

      expect(totals.subtotalMinor, 3048);
      expect(totals.discountMinor, 0);
    });

    test('applies the discount only to the eligible product', () {
      final totals = CheckoutTotals.fromItems([
        fullPriceItem,
        otherItem,
      ], coupon: productCoupon);

      expect(totals.discountMinor, 650);
      expect(totals.discountedSubtotalMinor, 2398);
    });

    test('a coupon for a missing product leaves the total unchanged', () {
      final totals = CheckoutTotals.fromItems([
        otherItem,
      ], coupon: productCoupon);

      expect(totals.discountMinor, 0);
      expect(totals.totalMinor, 985);
    });

    test('rounds a half-cent coupon discount up', () {
      final item = CartItem(product: makeProduct(priceMinor: 105), quantity: 1);
      const coupon = Coupon(
        code: 'SAVE10',
        productId: 1,
        discountPercentage: 10,
      );

      final totals = CheckoutTotals.fromItems([item], coupon: coupon);

      expect(totals.discountMinor, 11);
      expect(totals.discountedSubtotalMinor, 94);
    });

    test('rounds tax to the nearest cent on either side of a half cent', () {
      final belowHalf = CartItem(
        product: makeProduct(priceMinor: 106),
        quantity: 1,
      );
      final aboveHalf = CartItem(
        product: makeProduct(priceMinor: 107),
        quantity: 1,
      );

      expect(CheckoutTotals.fromItems([belowHalf]).taxMinor, 8);
      expect(CheckoutTotals.fromItems([aboveHalf]).taxMinor, 9);
    });

    test('charges tax on the discounted subtotal and adds shipping once', () {
      final totals = CheckoutTotals.fromItems([
        fullPriceItem,
        otherItem,
      ], coupon: productCoupon);

      expect(totals.taxMinor, 192);
      expect(totals.shippingMinor, 499);
      expect(totals.totalMinor, 3089);
    });

    test('a fully discounted eligible line still incurs shipping', () {
      const coupon = Coupon(
        code: 'FREE',
        productId: 1,
        discountPercentage: 100,
      );

      final totals = CheckoutTotals.fromItems([fullPriceItem], coupon: coupon);

      expect(totals.taxMinor, 0);
      expect(totals.totalMinor, 499);
    });
  });
}
