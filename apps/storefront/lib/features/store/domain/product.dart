import 'package:storefront/features/store/domain/brand.dart';
import 'package:storefront/features/store/domain/category.dart';

class Product {
  final int id;
  final DateTime createdAt;
  final String name;
  final String description;
  final Brand brand;
  final List<String> imageUrls;
  final Category category;
  final int stockQuantity;
  final int priceMinor;
  final int? originalPriceMinor;

  const Product({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.description,
    required this.brand,
    required this.imageUrls,
    required this.category,
    required this.stockQuantity,
    required this.priceMinor,
    this.originalPriceMinor,
  });

  bool get isInStock => stockQuantity > 0;

  int? get discountPercentage {
    final original = originalPriceMinor;
    if (original == null || original <= 0 || original <= priceMinor) {
      return null;
    }
    return ((original - priceMinor) / original * 100).round();
  }
}
