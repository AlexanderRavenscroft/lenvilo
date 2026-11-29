import 'dart:async';
import 'dart:io';

import 'package:lenvilo_catalog/lenvilo_catalog.dart'
    show Category, HomeBanner, Product;
import 'package:lenvilo_logging/lenvilo_logging.dart';
import 'package:storefront/features/store/domain/store_exception.dart';
import 'package:storefront/features/store/domain/store_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StoreRepositoryImpl implements StoreRepository {
  static const _productFields =
      'id, created_at, name, description, image_urls, stock_quantity, '
      'price_minor, original_price_minor, '
      'brand:brands(id, name, logo_url, is_verified)';
  static const _productColumns =
      '$_productFields, category:categories(id, name)';

  final _supabaseClient = Supabase.instance.client;

  @override
  Future<List<Product>> getLatestProducts({int limit = 6}) async {
    try {
      final rows = await _supabaseClient
          .from('products')
          .select(_productColumns)
          .order('created_at', ascending: false)
          .order('id', ascending: false)
          .limit(limit);

      return List<Product>.unmodifiable(rows.map(Product.fromJson));
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<List<Product>> getProducts({
    int limit = 30,
    int? categoryId,
    String searchQuery = '',
  }) async {
    try {
      var query = _supabaseClient
          .from('products')
          .select('$_productFields, category:categories!inner(id, name)');

      if (categoryId != null) {
        query = query.eq('category.id', categoryId);
      }

      final search = searchQuery.trim();
      if (search.isNotEmpty) {
        final pattern = search
            .replaceAll('\\', '\\\\')
            .replaceAll('%', r'\%')
            .replaceAll('_', r'\_');
        query = query.ilike('name', '%$pattern%');
      }

      final rows = await query.order('id').limit(limit);

      return List<Product>.unmodifiable(rows.map(Product.fromJson));
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<Product?> getProduct(int id) async {
    try {
      final row = await _supabaseClient
          .from('products')
          .select(_productColumns)
          .eq('id', id)
          .maybeSingle();

      return row == null ? null : Product.fromJson(row);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<List<Category>> getCategories() async {
    try {
      final rows = await _supabaseClient
          .from('categories')
          .select('id, name')
          .order('name');
      return List<Category>.unmodifiable(rows.map(Category.fromJson));
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<List<HomeBanner>> getHomeBanners() async {
    try {
      final rows = await _supabaseClient
          .from('home_banners')
          .select('id, title, description, image_url')
          .order('id');
      return List<HomeBanner>.unmodifiable(rows.map(HomeBanner.fromJson));
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<List<Product>> getWishlistProducts(String userId) async {
    try {
      final rows = await _supabaseClient
          .from('wishlist_items')
          .select('product:products!inner($_productColumns)')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .order('product_id');

      return List<Product>.unmodifiable(
        rows.map(
          (row) => Product.fromJson(row['product'] as Map<String, dynamic>),
        ),
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<void> addToWishlist(String userId, int productId) async {
    try {
      await _supabaseClient
          .from('wishlist_items')
          .upsert(
            {'user_id': userId, 'product_id': productId},
            onConflict: 'user_id,product_id',
            ignoreDuplicates: true,
          );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<void> removeFromWishlist(String userId, int productId) async {
    try {
      await _supabaseClient
          .from('wishlist_items')
          .delete()
          .eq('user_id', userId)
          .eq('product_id', productId);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  StoreException _mapException(Object error, StackTrace stackTrace) {
    if (error is SocketException ||
        error is HttpException ||
        error is TimeoutException) {
      return const StoreException(StoreExceptionCode.network);
    }

    log.e('Store request failed', error: error, stackTrace: stackTrace);
    if (error is PostgrestException) {
      return StoreException(switch (error.code) {
        '401' ||
        'PGRST301' ||
        'PGRST302' ||
        'PGRST303' => StoreExceptionCode.unauthenticated,
        '403' || '42501' => StoreExceptionCode.permissionDenied,
        _ => StoreExceptionCode.unknown,
      });
    }
    return const StoreException(StoreExceptionCode.unknown);
  }
}
