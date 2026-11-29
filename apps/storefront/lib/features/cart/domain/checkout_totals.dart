import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Coupon;
import 'package:storefront/features/cart/domain/cart_item.dart';

class CheckoutTotals {
  static const taxPercentage = 8;
  static const shippingFeeMinor = 499;

  final int subtotalMinor;
  final int discountMinor;

  const CheckoutTotals._({
    required this.subtotalMinor,
    required this.discountMinor,
  });

  factory CheckoutTotals.fromItems(List<CartItem> items, {Coupon? coupon}) {
    var subtotal = 0;
    var eligibleSubtotal = 0;
    for (final item in items) {
      final total = item.totalPriceMinor;
      subtotal += total;
      if (item.product.id == coupon?.productId) eligibleSubtotal += total;
    }

    return CheckoutTotals._(
      subtotalMinor: subtotal,
      discountMinor:
          (eligibleSubtotal * (coupon?.discountPercentage ?? 0) + 50) ~/ 100,
    );
  }

  int get discountedSubtotalMinor => subtotalMinor - discountMinor;

  int get taxMinor => (discountedSubtotalMinor * taxPercentage + 50) ~/ 100;

  int get shippingMinor => shippingFeeMinor;

  int get totalMinor => discountedSubtotalMinor + taxMinor + shippingMinor;
}
