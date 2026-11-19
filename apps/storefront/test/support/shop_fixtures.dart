import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/cart/domain/coupon.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:storefront/features/store/domain/brand.dart';
import 'package:storefront/features/store/domain/category.dart';
import 'package:storefront/features/store/domain/product.dart';

Product makeProduct({int id = 1, int priceMinor = 1299}) {
  return Product(
    id: id,
    createdAt: DateTime.utc(2026, 1, 1),
    name: 'Product $id',
    description: '',
    brand: const Brand(id: 1, name: 'Test brand', isVerified: false),
    imageUrls: const [],
    category: const Category(id: 1, name: 'Test category'),
    stockQuantity: 10,
    priceMinor: priceMinor,
  );
}

final fullPriceItem = CartItem(product: makeProduct(), quantity: 2);
final otherItem = CartItem(
  product: makeProduct(id: 2, priceMinor: 450),
  quantity: 1,
);

const productCoupon = Coupon(
  code: 'SAVE25',
  productId: 1,
  discountPercentage: 25,
);

const shippingAddress = UserAddress(
  id: 'address-1',
  recipientName: 'Alex Rivera',
  phoneNumber: '555-0101',
  addressLine1: '25 Market Street',
  city: 'Austin',
  state: 'TX',
  postalCode: '78701',
  countryCode: 'US',
);
