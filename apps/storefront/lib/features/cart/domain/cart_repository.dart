import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Coupon;
import 'package:storefront/features/cart/domain/cart_item.dart';

abstract interface class CartRepository {
  Future<Coupon?> getCoupon(String code);

  Future<List<CartItem>> getItems(String userId);

  Future<CartItem> setQuantity(String userId, int productId, int quantity);

  Future<void> removeProducts(String userId, List<int> productIds);
}
