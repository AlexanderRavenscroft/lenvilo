part of 'cart_cubit.dart';

@immutable
sealed class CartState {
  const CartState();

  List<CartItem> get items => const [];

  bool get isEmpty => items.isEmpty;

  bool get isBusy => this is CartLoading || this is CartSaving;

  int get totalQuantity =>
      items.fold(0, (total, item) => total + item.quantity);

  int get totalPriceMinor =>
      items.fold(0, (total, item) => total + item.totalPriceMinor);

  int quantityOf(int productId) {
    for (final item in items) {
      if (item.product.id == productId) return item.quantity;
    }
    return 0;
  }
}

final class CartLoading extends CartState {
  @override
  final List<CartItem> items;

  CartLoading(List<CartItem> items) : items = List.unmodifiable(items);
}

final class CartLoaded extends CartState {
  @override
  final List<CartItem> items;

  CartLoaded(List<CartItem> items) : items = List.unmodifiable(items);
}

final class CartSaving extends CartState {
  @override
  final List<CartItem> items;

  CartSaving(List<CartItem> items) : items = List.unmodifiable(items);
}

final class CartFailure extends CartState {
  final CartExceptionCode error;
  final List<CartItem>? previousItems;

  CartFailure(this.error, {List<CartItem>? items})
    : previousItems = items == null ? null : List.unmodifiable(items);

  @override
  List<CartItem> get items => previousItems ?? const [];
}
