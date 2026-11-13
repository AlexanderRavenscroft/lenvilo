import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/cart/domain/coupon.dart';

abstract interface class CartRepository {
  Future<Coupon?> getCoupon(String code);

  Future<List<CartItem>> getItems(String userId);

  Future<CartItem> setQuantity(String userId, int productId, int quantity);

  Future<void> removeProduct(String userId, int productId);

  Future<void> removeProducts(String userId, List<int> productIds);
}
