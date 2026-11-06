import 'dart:async';
import 'dart:io';

import 'package:storefront/features/store/domain/brand.dart';
import 'package:storefront/features/store/domain/category.dart';
import 'package:storefront/features/store/domain/home_banner.dart';
import 'package:storefront/features/store/domain/product.dart';
import 'package:storefront/features/store/domain/store_exception.dart';
import 'package:storefront/features/store/domain/store_repository.dart';
import 'package:storefront/utils/app_logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StoreRepositoryImpl implements StoreRepository {
  final _supabaseClient = Supabase.instance.client;

  @override
  Future<List<Product>> getLatestProducts({int limit = 6}) async {
    try {
      var rows = await _supabaseClient
          .from('products')
          .select('*, brand:brands(*), category:categories(*)')
          .order('created_at', ascending: false)
          .order('id', ascending: false)
          .limit(limit);

      return List<Product>.unmodifiable(rows.map(_mapProduct));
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
          .select('*, brand:brands(*), category:categories!inner(*)');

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

      return List<Product>.unmodifiable(rows.map(_mapProduct));
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<Product?> getProduct(int id) async {
    try {
      final row = await _supabaseClient
          .from('products')
          .select('*, brand:brands(*), category:categories(*)')
          .eq('id', id)
          .maybeSingle();

      return row == null ? null : _mapProduct(row);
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
      return List<Category>.unmodifiable(rows.map(_mapCategory));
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
      return List<HomeBanner>.unmodifiable(rows.map(_mapHomeBanner));
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<List<Product>> getWishlistProducts(String userId) async {
    try {
      final rows = await _supabaseClient
          .from('wishlist_items')
          .select(
            'product:products!inner(*, brand:brands(*), category:categories(*))',
          )
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .order('product_id');

      return List<Product>.unmodifiable(
        rows.map((row) => _mapProduct(row['product'] as Map<String, dynamic>)),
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

  Product _mapProduct(Map<String, dynamic> row) {
    return Product(
      id: row['id'] as int,
      createdAt: DateTime.parse(row['created_at'] as String),
      name: row['name'] as String,
      description: row['description'] as String,
      brand: _mapBrand(row['brand'] as Map<String, dynamic>),
      category: _mapCategory(row['category'] as Map<String, dynamic>),
      imageUrls: List<String>.unmodifiable(
        (row['image_urls'] as List).cast<String>(),
      ),
      stockQuantity: row['stock_quantity'] as int,
      priceMinor: row['price_minor'] as int,
      originalPriceMinor: row['original_price_minor'] as int?,
    );
  }

  Brand _mapBrand(Map<String, dynamic> row) {
    return Brand(
      id: row['id'] as int,
      name: row['name'] as String,
      logoUrl: row['logo_url'] as String?,
      isVerified: row['is_verified'] as bool,
    );
  }

  Category _mapCategory(Map<String, dynamic> row) {
    return Category(id: row['id'] as int, name: row['name'] as String);
  }

  HomeBanner _mapHomeBanner(Map<String, dynamic> row) {
    return HomeBanner(
      id: row['id'] as int,
      title: row['title'] as String,
      description: row['description'] as String,
      imageUrl: row['image_url'] as String,
    );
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
