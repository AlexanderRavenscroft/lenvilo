import 'dart:async';

import 'package:admin/data/catalog_queries.dart';
import 'package:admin/data/catalog_save_exception.dart';
import 'package:admin/features/brands/brands_repository.dart';
import 'package:admin/features/categories/categories_repository.dart';
import 'package:admin/features/products/product_draft.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef ProductCatalog = ({
  List<Product> products,
  List<Category> categories,
  List<Brand> brands,
});

final class ProductsRepository {
  static const _productColumns =
      'id, created_at, name, description, price_minor, original_price_minor, '
      'stock_quantity, image_urls, category:categories(${CategoriesRepository.columns}), '
      'brand:brands(${BrandsRepository.columns})';

  final SupabaseClient _client;
  final BrandsRepository _brands;
  final CategoriesRepository _categories;

  ProductsRepository(this._client, this._brands, this._categories);

  Future<void> remove(int id) =>
      removeCatalogRow(_client.from('products'), id, 'product');

  Future<ProductCatalog> load() async {
    final (categories, brands, rows) = await (
      _categories.load(),
      _brands.load(),
      loadCatalogRowsById(_client.from('products'), _productColumns),
    ).wait;

    return (
      products: List<Product>.unmodifiable(rows.map(Product.fromJson)),
      categories: categories,
      brands: brands,
    );
  }

  Future<Product> create(ProductDraft draft) => _save(
    () => _client
        .from('products')
        .insert(_values(draft))
        .select(_productColumns)
        .single(),
  );

  Future<Product> update(int id, ProductDraft draft) => _save(
    () => _client
        .from('products')
        .update(_values(draft))
        .eq('id', id)
        .select(_productColumns)
        .single(),
  );

  Future<Product> _save(Future<Map<String, dynamic>> Function() write) async {
    try {
      return Product.fromJson(await write());
    } on PostgrestException catch (error, stackTrace) {
      Error.throwWithStackTrace(
        CatalogSaveException('product', error),
        stackTrace,
      );
    }
  }

  Map<String, Object?> _values(ProductDraft draft) => {
    'name': draft.name,
    'description': draft.description,
    'category_id': draft.categoryId,
    'brand_id': draft.brandId,
    'price_minor': draft.priceMinor,
    'original_price_minor': draft.originalPriceMinor,
    'stock_quantity': draft.stockQuantity,
    'image_urls': draft.imageUrls,
  };
}
