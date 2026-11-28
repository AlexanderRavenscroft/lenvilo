import 'package:admin/data/catalog_save_exception.dart';
import 'package:admin/features/brands/brand_draft.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Brand;
import 'package:supabase_flutter/supabase_flutter.dart';

final class BrandsRepository {
  static const columns = 'id, name, logo_url, is_verified';
  final SupabaseClient _client;

  BrandsRepository(this._client);

  Future<List<Brand>> load() async {
    const pageSize = 100;
    final brands = <Brand>[];

    while (true) {
      final rows = await _client
          .from('brands')
          .select(columns)
          .order('name', ascending: false)
          .order('id', ascending: true)
          .range(brands.length, brands.length + pageSize - 1);
      brands.addAll(rows.map(fromRow));
      if (rows.length < pageSize) return List<Brand>.unmodifiable(brands);
    }
  }

  Future<Brand> save(BrandDraft draft, {int? id}) async {
    final table = _client.from('brands');
    final values = {
      'name': draft.name,
      'logo_url': draft.logoUrl,
      'is_verified': draft.isVerified,
    };
    try {
      final write = id == null
          ? table.insert(values)
          : table.update(values).eq('id', id);
      return fromRow(await write.select(columns).single());
    } on PostgrestException catch (error, stackTrace) {
      Error.throwWithStackTrace(
        CatalogSaveException('brand', error),
        stackTrace,
      );
    }
  }

  static Brand fromRow(Map<String, dynamic> row) => Brand(
    id: row['id'] as int,
    name: row['name'] as String,
    logoUrl: row['logo_url'] as String?,
    isVerified: row['is_verified'] as bool,
  );
}
