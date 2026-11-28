import 'package:flutter_test/flutter_test.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Product;
import 'package:storefront/features/store/domain/store_repository.dart';

class FakeStoreRepository extends Fake implements StoreRepository {
  final catalogRequests = <(int?, String)>[];
  final wishlistLoads = <String>[];
  final wishlistAdds = <(String, int)>[];
  final wishlistRemovals = <(String, int)>[];
  int latestRequests = 0;

  Future<List<Product>> Function(int? categoryId, String query)? onCatalog;
  Future<List<Product>> Function()? onLatest;
  Future<List<Product>> Function(String userId)? onWishlistLoad;
  Future<void> Function()? onWishlistAdd;
  Future<void> Function()? onWishlistRemove;

  @override
  Future<List<Product>> getProducts({
    int limit = 30,
    int? categoryId,
    String searchQuery = '',
  }) async {
    catalogRequests.add((categoryId, searchQuery));
    return await onCatalog!(categoryId, searchQuery);
  }

  @override
  Future<List<Product>> getLatestProducts({int limit = 6}) async {
    latestRequests++;
    return await onLatest!();
  }

  @override
  Future<List<Product>> getWishlistProducts(String userId) async {
    wishlistLoads.add(userId);
    return await onWishlistLoad!(userId);
  }

  @override
  Future<void> addToWishlist(String userId, int productId) async {
    wishlistAdds.add((userId, productId));
    await onWishlistAdd!();
  }

  @override
  Future<void> removeFromWishlist(String userId, int productId) async {
    wishlistRemovals.add((userId, productId));
    await onWishlistRemove!();
  }
}
