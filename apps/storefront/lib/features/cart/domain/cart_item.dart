import 'package:storefront/features/store/domain/product.dart';

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  int get totalPriceMinor => product.priceMinor * quantity;
}
