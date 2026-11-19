import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/cart/domain/coupon.dart';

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
    return CheckoutTotals._(
      subtotalMinor: items.fold(0, (sum, item) => sum + item.totalPriceMinor),
      discountMinor: coupon?.discountMinor(items) ?? 0,
    );
  }

  int get discountedSubtotalMinor => subtotalMinor - discountMinor;

  int get taxMinor => (discountedSubtotalMinor * taxPercentage + 50) ~/ 100;

  int get shippingMinor => shippingFeeMinor;

  int get totalMinor => discountedSubtotalMinor + taxMinor + shippingMinor;
}
