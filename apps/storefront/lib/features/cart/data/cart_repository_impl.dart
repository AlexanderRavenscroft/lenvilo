import 'dart:async';
import 'dart:io';

import 'package:storefront/features/cart/domain/cart_exception.dart';
import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/cart/domain/cart_repository.dart';
import 'package:storefront/features/cart/domain/coupon.dart';
import 'package:storefront/features/store/data/product_mapper.dart';
import 'package:storefront/utils/app_logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CartRepositoryImpl implements CartRepository {
  static const _itemColumns =
      'quantity, product:products!inner(*, brand:brands(*), category:categories(*))';

  final _supabaseClient = Supabase.instance.client;

  @override
  Future<Coupon?> getCoupon(String code) async {
    final normalized = code.trim().toLowerCase();
    if (!RegExp(r'^[a-z0-9_-]{1,64}$').hasMatch(normalized)) return null;
    try {
      final row = await _supabaseClient
          .from('coupons')
          .select('code, product_id, discount_percentage')
          .eq('code', normalized)
          .maybeSingle()
          .timeout(const Duration(seconds: 15));
      if (row == null) return null;
      return Coupon(
        code: row['code'] as String,
        productId: row['product_id'] as int,
        discountPercentage: row['discount_percentage'] as int,
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<List<CartItem>> getItems(String userId) async {
    try {
      final rows = await _supabaseClient
          .from('cart_items')
          .select(_itemColumns)
          .eq('user_id', userId)
          .order('created_at')
          .order('product_id');

      return List<CartItem>.unmodifiable(rows.map(_mapItem));
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<CartItem> setQuantity(
    String userId,
    int productId,
    int quantity,
  ) async {
    try {
      final row = await _supabaseClient
          .from('cart_items')
          .upsert({
            'user_id': userId,
            'product_id': productId,
            'quantity': quantity,
          }, onConflict: 'user_id,product_id')
          .select(_itemColumns)
          .single();

      return _mapItem(row);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<void> removeProduct(String userId, int productId) async {
    try {
      await _supabaseClient
          .from('cart_items')
          .delete()
          .eq('user_id', userId)
          .eq('product_id', productId);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<void> removeProducts(String userId, List<int> productIds) async {
    if (productIds.isEmpty) return;
    try {
      await _supabaseClient
          .from('cart_items')
          .delete()
          .eq('user_id', userId)
          .inFilter('product_id', productIds);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  CartItem _mapItem(Map<String, dynamic> row) => CartItem(
    product: ProductMapper.fromJson(row['product'] as Map<String, dynamic>),
    quantity: row['quantity'] as int,
  );

  CartException _mapException(Object error, StackTrace stackTrace) {
    if (error is SocketException ||
        error is HttpException ||
        error is TimeoutException) {
      return const CartException(CartExceptionCode.network);
    }

    log.e('Cart request failed', error: error, stackTrace: stackTrace);
    if (error is PostgrestException) {
      return CartException(switch (error.code) {
        '401' ||
        'PGRST301' ||
        'PGRST302' ||
        'PGRST303' => CartExceptionCode.unauthenticated,
        '403' || '42501' => CartExceptionCode.permissionDenied,
        _ => CartExceptionCode.unknown,
      });
    }
    return const CartException(CartExceptionCode.unknown);
  }
}
