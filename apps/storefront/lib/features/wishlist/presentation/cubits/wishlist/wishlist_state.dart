part of 'wishlist_cubit.dart';

@immutable
sealed class WishlistState {
  const WishlistState();
}

final class WishlistLoading extends WishlistState {
  const WishlistLoading();
}

final class WishlistLoaded extends WishlistState {
  final List<Product> products;

  WishlistLoaded(List<Product> products)
    : products = List.unmodifiable(products);
}

final class WishlistSaving extends WishlistState {
  final List<Product> products;

  WishlistSaving(List<Product> products)
    : products = List.unmodifiable(products);
}

final class WishlistFailure extends WishlistState {
  final StoreExceptionCode error;
  final List<Product>? products;

  WishlistFailure(this.error, {List<Product>? products})
    : products = products == null ? null : List.unmodifiable(products);
}
