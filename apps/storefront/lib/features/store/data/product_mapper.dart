import 'package:storefront/features/store/domain/brand.dart';
import 'package:storefront/features/store/domain/category.dart';
import 'package:storefront/features/store/domain/product.dart';

abstract final class ProductMapper {
  static Product fromJson(Map<String, dynamic> row) {
    final brand = row['brand'] as Map<String, dynamic>;
    final category = row['category'] as Map<String, dynamic>;

    return Product(
      id: row['id'] as int,
      createdAt: DateTime.parse(row['created_at'] as String),
      name: row['name'] as String,
      description: row['description'] as String,
      brand: Brand(
        id: brand['id'] as int,
        name: brand['name'] as String,
        logoUrl: brand['logo_url'] as String?,
        isVerified: brand['is_verified'] as bool,
      ),
      category: Category(
        id: category['id'] as int,
        name: category['name'] as String,
      ),
      imageUrls: List<String>.unmodifiable(
        (row['image_urls'] as List).cast<String>(),
      ),
      stockQuantity: row['stock_quantity'] as int,
      priceMinor: row['price_minor'] as int,
      originalPriceMinor: row['original_price_minor'] as int?,
    );
  }
}
