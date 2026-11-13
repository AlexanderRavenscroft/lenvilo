import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';

class CheckoutReceipt {
  final String paymentId;
  final DateTime paidAt;
  final List<CartItem> items;
  final UserAddress shippingAddress;
  final int totalMinor;
  final String currency;
  final String? couponCode;
  final int discountMinor;
  final int shippingMinor;
  final int taxMinor;

  CheckoutReceipt({
    required this.paymentId,
    required this.paidAt,
    required List<CartItem> items,
    required this.shippingAddress,
    required this.totalMinor,
    required this.currency,
    this.couponCode,
    this.discountMinor = 0,
    this.shippingMinor = 0,
    this.taxMinor = 0,
  }) : items = List.unmodifiable(items);
}

class CheckoutTotals {
  static const taxPercentage = 8;
  static const shippingFeeMinor = 499;

  final int subtotalMinor;
  final int discountMinor;

  const CheckoutTotals({
    required this.subtotalMinor,
    required this.discountMinor,
  });

  int get discountedSubtotalMinor => subtotalMinor - discountMinor;

  int get taxMinor => (discountedSubtotalMinor * taxPercentage + 50) ~/ 100;

  int get shippingMinor => shippingFeeMinor;

  int get totalMinor => discountedSubtotalMinor + taxMinor + shippingMinor;
}
