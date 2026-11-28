final class ProductDraft {
  final String name;
  final String description;
  final int categoryId;
  final int brandId;
  final int priceMinor;
  final int? originalPriceMinor;
  final int stockQuantity;
  final List<String> imageUrls;

  ProductDraft({
    required this.name,
    required this.description,
    required this.categoryId,
    required this.brandId,
    required this.priceMinor,
    required this.originalPriceMinor,
    required this.stockQuantity,
    required List<String> imageUrls,
  }) : imageUrls = List.unmodifiable(imageUrls);
}
