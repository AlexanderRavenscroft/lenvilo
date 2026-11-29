import 'package:admin/data/catalog_queries.dart';
import 'package:admin/data/catalog_save_exception.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Category;
import 'package:supabase_flutter/supabase_flutter.dart';

final class CategoriesRepository {
  static const columns = 'id, name';
  final SupabaseClient _client;

  CategoriesRepository(this._client);

  Future<void> remove(int id) =>
      removeCatalogRow(_client.from('categories'), id, 'category');

  Future<List<Category>> load() async {
    const pageSize = 100;
    final categories = <Category>[];

    while (true) {
      final rows = await _client
          .from('categories')
          .select(columns)
          .order('name', ascending: false)
          .order('id', ascending: true)
          .range(categories.length, categories.length + pageSize - 1);
      categories.addAll(rows.map(Category.fromJson));
      if (rows.length < pageSize) {
        return List<Category>.unmodifiable(categories);
      }
    }
  }

  Future<Category> save(String name, {int? id}) async {
    final table = _client.from('categories');
    final values = {'name': name};
    try {
      final write = id == null
          ? table.insert(values)
          : table.update(values).eq('id', id);
      return Category.fromJson(await write.select(columns).single());
    } on PostgrestException catch (error, stackTrace) {
      Error.throwWithStackTrace(
        CatalogSaveException('category', error),
        stackTrace,
      );
    }
  }
}
