import 'package:storefront/features/cart/domain/cart_item.dart';

class Coupon {
  final String code;
  final int productId;
  final int discountPercentage;

  const Coupon({
    required this.code,
    required this.productId,
    required this.discountPercentage,
  });

  int discountMinor(List<CartItem> items) {
    final eligibleTotal = items
        .where((item) => item.product.id == productId)
        .fold(0, (sum, item) => sum + item.totalPriceMinor);
    return (eligibleTotal * discountPercentage + 50) ~/ 100;
  }
}
