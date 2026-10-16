/// Temporary presentation model until the store has a backend catalog.
class ProductModel {
  final String id;
  final String name;
  final String publisher;
  final String imageUrl;
  final double price;
  final double? originalPrice;

  const ProductModel({
    required this.id,
    required this.name,
    required this.publisher,
    required this.imageUrl,
    required this.price,
    this.originalPrice,
  });

  int? get discountPercentage {
    final original = originalPrice;
    if (original == null) return null;
    return ((original - price) / original * 100).round();
  }
}
