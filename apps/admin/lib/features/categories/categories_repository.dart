import 'package:admin/data/catalog_removal.dart';
import 'package:admin/data/catalog_saving.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Category;
import 'package:supabase_flutter/supabase_flutter.dart';

final class CategoriesRepository {
  static const columns = 'id, name';
  final SupabaseClient _client;

  CategoriesRepository(this._client);

  Future<void> remove(int id) =>
      removeCatalogRow(_client.from('categories'), id, 'category');

  Future<List<Category>> load() async {
    final rows = await _client.from('categories').select(columns);
    return sortedByName(rows.map(Category.fromJson));
  }

  Future<Category> save(String name, {int? id}) {
    final table = _client.from('categories');
    final values = {'name': name};
    return saveCatalogRow('category', () async {
      final write = id == null
          ? table.insert(values)
          : table.update(values).eq('id', id);
      return Category.fromJson(await write.select(columns).single());
    });
  }

  static List<Category> sortedByName(Iterable<Category> categories) {
    final sorted = categories.toList();
    sorted.sort((a, b) {
      final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return byName == 0 ? a.id.compareTo(b.id) : byName;
    });
    return List<Category>.unmodifiable(sorted);
  }
}
