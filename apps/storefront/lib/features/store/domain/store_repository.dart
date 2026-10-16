import 'package:storefront/features/store/domain/product.dart';

abstract interface class StoreRepository {
  Future<List<Product>> getProducts({int limit = 6});

  Future<Product?> getProduct(int id);
}
