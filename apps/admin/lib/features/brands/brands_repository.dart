import 'package:admin/data/catalog_removal.dart';
import 'package:admin/data/catalog_saving.dart';
import 'package:admin/features/brands/brand_draft.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Brand;
import 'package:supabase_flutter/supabase_flutter.dart';

final class BrandsRepository {
  static const columns = 'id, name, logo_url, is_verified';
  final SupabaseClient _client;

  BrandsRepository(this._client);

  Future<void> remove(int id) =>
      removeCatalogRow(_client.from('brands'), id, 'brand');

  Future<List<Brand>> load() async {
    final rows = await _client.from('brands').select(columns);
    return sortedByName(rows.map(Brand.fromJson));
  }

  Future<Brand> save(BrandDraft draft, {int? id}) {
    final table = _client.from('brands');
    final values = {
      'name': draft.name,
      'logo_url': draft.logoUrl,
      'is_verified': draft.isVerified,
    };
    return saveCatalogRow('brand', () async {
      final write = id == null
          ? table.insert(values)
          : table.update(values).eq('id', id);
      return Brand.fromJson(await write.select(columns).single());
    });
  }

  static List<Brand> sortedByName(Iterable<Brand> brands) {
    final sorted = brands.toList();
    sorted.sort((a, b) {
      final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return byName == 0 ? a.id.compareTo(b.id) : byName;
    });
    return List<Brand>.unmodifiable(sorted);
  }
}
