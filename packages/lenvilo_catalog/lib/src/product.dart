import 'brand.dart';
import 'category.dart';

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

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as int,
    createdAt: DateTime.parse(json['created_at'] as String),
    name: json['name'] as String,
    description: json['description'] as String,
    brand: Brand.fromJson(json['brand'] as Map<String, dynamic>),
    imageUrls: List<String>.unmodifiable(
      (json['image_urls'] as List).cast<String>(),
    ),
    category: Category.fromJson(json['category'] as Map<String, dynamic>),
    stockQuantity: json['stock_quantity'] as int,
    priceMinor: json['price_minor'] as int,
    originalPriceMinor: json['original_price_minor'] as int?,
  );

  bool get isInStock => stockQuantity > 0;

  int? get discountPercentage {
    final original = originalPriceMinor;
    if (original == null || original <= 0 || original <= priceMinor) {
      return null;
    }
    return ((original - priceMinor) / original * 100).round();
  }
}
