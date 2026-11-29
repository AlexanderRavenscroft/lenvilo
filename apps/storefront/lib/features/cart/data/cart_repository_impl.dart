import 'dart:async';
import 'dart:io';

import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Coupon, Product;
import 'package:lenvilo_logging/lenvilo_logging.dart';
import 'package:storefront/features/cart/domain/cart_exception.dart';
import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/cart/domain/cart_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CartRepositoryImpl implements CartRepository {
  static const _readTimeout = Duration(seconds: 15);
  static const _itemColumns =
      'quantity, product:products!inner('
      'id, created_at, name, description, image_urls, stock_quantity, '
      'price_minor, original_price_minor, '
      'brand:brands(id, name, logo_url, is_verified), '
      'category:categories(id, name))';

  final _supabaseClient = Supabase.instance.client;

  @override
  Future<Coupon?> getCoupon(String code) async {
    final normalized = Coupon.parseCode(code);
    if (normalized == null) return null;
    try {
      final row = await _supabaseClient
          .from('coupons')
          .select('code, product_id, discount_percentage')
          .eq('code', normalized)
          .maybeSingle()
          .timeout(_readTimeout);
      return row == null ? null : Coupon.fromJson(row);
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
          .order('product_id')
          .timeout(_readTimeout);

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
    product: Product.fromJson(row['product'] as Map<String, dynamic>),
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
