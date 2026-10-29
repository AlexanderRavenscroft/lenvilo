import 'package:storefront/features/store/domain/category.dart';
import 'package:storefront/features/store/domain/product.dart';

abstract interface class StoreRepository {
  Future<List<Product>> getLatestProducts({int limit = 6});

  Future<List<Product>> getProducts({
    int limit = 6,
    int? categoryId,
    String searchQuery = '',
  });

  Future<List<Category>> getCategories();

  Future<Product?> getProduct(int id);
}
