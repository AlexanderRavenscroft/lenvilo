import 'dart:async';

import 'package:admin/data/catalog_removal.dart';
import 'package:admin/data/catalog_saving.dart';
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
      _client
          .from('products')
          .select(_productColumns)
          .order('id', ascending: false),
    ).wait;

    return (
      products: List<Product>.unmodifiable(rows.map(Product.fromJson)),
      categories: categories,
      brands: brands,
    );
  }

  Future<Product> save(ProductDraft draft, {int? id}) {
    final table = _client.from('products');
    final values = <String, Object?>{
      'name': draft.name,
      'description': draft.description,
      'category_id': draft.categoryId,
      'brand_id': draft.brandId,
      'price_minor': draft.priceMinor,
      'original_price_minor': draft.originalPriceMinor,
      'stock_quantity': draft.stockQuantity,
      'image_urls': draft.imageUrls,
    };
    return saveCatalogRow('product', () async {
      final write = id == null
          ? table.insert(values)
          : table.update(values).eq('id', id);
      return Product.fromJson(await write.select(_productColumns).single());
    });
  }
}
