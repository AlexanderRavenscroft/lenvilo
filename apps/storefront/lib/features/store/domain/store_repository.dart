import 'package:storefront/features/store/domain/category.dart';
import 'package:storefront/features/store/domain/product.dart';

abstract interface class StoreRepository {
  Future<List<Category>> getCategories();

  Future<List<Product>> getProducts({int limit = 6, int? categoryId});

  Future<Product?> getProduct(int id);
}
