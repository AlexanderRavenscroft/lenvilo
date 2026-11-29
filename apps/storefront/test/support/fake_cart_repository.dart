import 'package:flutter_test/flutter_test.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Coupon;
import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/cart/domain/cart_repository.dart';

class FakeCartRepository extends Fake implements CartRepository {
  final loads = <String>[];
  final writes = <(String, int, int)>[];
  final removals = <(String, List<int>)>[];
  final couponLookups = <String>[];

  Future<List<CartItem>> Function(String userId)? onLoad;
  Future<CartItem> Function(int productId, int quantity)? onWrite;
  Future<void> Function()? onRemove;
  Future<Coupon?> Function(String code)? onCouponLookup;

  @override
  Future<List<CartItem>> getItems(String userId) async {
    loads.add(userId);
    return await onLoad!(userId);
  }

  @override
  Future<CartItem> setQuantity(
    String userId,
    int productId,
    int quantity,
  ) async {
    writes.add((userId, productId, quantity));
    return await onWrite!(productId, quantity);
  }

  @override
  Future<void> removeProducts(String userId, List<int> productIds) async {
    removals.add((userId, List.of(productIds)));
    await onRemove!();
  }

  @override
  Future<Coupon?> getCoupon(String code) async {
    couponLookups.add(code);
    return await onCouponLookup!(code);
  }
}
