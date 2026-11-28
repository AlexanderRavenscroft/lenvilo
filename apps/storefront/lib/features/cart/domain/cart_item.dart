import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Product;

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  int get totalPriceMinor => product.priceMinor * quantity;
}
