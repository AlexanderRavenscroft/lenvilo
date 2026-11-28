import 'dart:async';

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

  Future<ProductCatalog> load() async {
    final (categories, brands, rows) = await (
      _categories.load(),
      _brands.load(),
      _loadProducts(),
    ).wait;

    return (
      products: List<Product>.unmodifiable(rows.map(_product)),
      categories: categories,
      brands: brands,
    );
  }

  Future<List<Map<String, dynamic>>> _loadProducts() async {
    const pageSize = 100;
    final rows = <Map<String, dynamic>>[];
    int? beforeId;

    late List<Map<String, dynamic>> page;
    do {
      var query = _client.from('products').select(_productColumns);
      if (beforeId != null) query = query.lt('id', beforeId);
      page = await query.order('id', ascending: false).limit(pageSize);
      rows.addAll(page);
      if (page.isNotEmpty) beforeId = page.last['id'] as int;
    } while (page.isNotEmpty);
    return rows;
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
      return _product(await write());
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

  Product _product(Map<String, dynamic> row) => Product(
    id: row['id'] as int,
    createdAt: DateTime.parse(row['created_at'] as String),
    name: row['name'] as String,
    description: row['description'] as String,
    category: CategoriesRepository.fromRow(
      row['category'] as Map<String, dynamic>,
    ),
    brand: BrandsRepository.fromRow(row['brand'] as Map<String, dynamic>),
    priceMinor: row['price_minor'] as int,
    originalPriceMinor: row['original_price_minor'] as int?,
    stockQuantity: row['stock_quantity'] as int,
    imageUrls: List<String>.unmodifiable(
      (row['image_urls'] as List).cast<String>(),
    ),
  );
}
