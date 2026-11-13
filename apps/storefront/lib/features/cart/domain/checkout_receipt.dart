import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';

class CheckoutReceipt {
  final String paymentId;
  final DateTime paidAt;
  final List<CartItem> items;
  final UserAddress shippingAddress;
  final int totalMinor;
  final String currency;

  CheckoutReceipt({
    required this.paymentId,
    required this.paidAt,
    required List<CartItem> items,
    required this.shippingAddress,
    required this.totalMinor,
    required this.currency,
  }) : items = List.unmodifiable(items);
}
