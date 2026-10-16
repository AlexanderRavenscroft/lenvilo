import 'package:storefront/features/store/presentation/models/brand_model.dart';

class ProductModel {
  final String id;
  final String name;
  final BrandModel brand;
  final List<String> imageUrls;
  final String description;
  final bool isInStock;
  final double price;
  final double? originalPrice;

  const ProductModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.imageUrls,
    required this.description,
    this.isInStock = true,
    required this.price,
    this.originalPrice,
  });

  String get imageUrl => imageUrls.first;

  int? get discountPercentage {
    final original = originalPrice;
    if (original == null) return null;
    return ((original - price) / original * 100).round();
  }
}
