import 'package:storefront/features/store/domain/category.dart';
import 'package:storefront/features/store/domain/home_banner.dart';
import 'package:storefront/features/store/domain/product.dart';

abstract interface class StoreRepository {
  Future<List<Product>> getLatestProducts({int limit = 6});

  Future<List<Product>> getProducts({
    int limit = 30,
    int? categoryId,
    String searchQuery = '',
  });

  Future<List<Category>> getCategories();

  Future<List<HomeBanner>> getHomeBanners();

  Future<Product?> getProduct(int id);

  Future<List<Product>> getWishlistProducts(String userId);

  Future<void> addToWishlist(String userId, int productId);

  Future<void> removeFromWishlist(String userId, int productId);
}
