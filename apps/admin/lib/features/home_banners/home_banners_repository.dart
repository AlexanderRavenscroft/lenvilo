import 'package:admin/data/catalog_queries.dart';
import 'package:admin/data/catalog_save_exception.dart';
import 'package:admin/features/home_banners/home_banner_draft.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show HomeBanner;
import 'package:supabase_flutter/supabase_flutter.dart';

final class HomeBannersRepository {
  static const _columns = 'id, title, description, image_url';
  final SupabaseClient _client;

  HomeBannersRepository(this._client);

  Future<void> remove(int id) =>
      removeCatalogRow(_client.from('home_banners'), id, 'banner');

  Future<List<HomeBanner>> load() async {
    final rows = await loadCatalogRowsById(
      _client.from('home_banners'),
      _columns,
    );
    return List<HomeBanner>.unmodifiable(rows.map(HomeBanner.fromJson));
  }

  Future<HomeBanner> save(HomeBannerDraft draft, {int? id}) async {
    final table = _client.from('home_banners');
    final values = {
      'title': draft.title,
      'description': draft.description,
      'image_url': draft.imageUrl,
    };
    try {
      final write = id == null
          ? table.insert(values)
          : table.update(values).eq('id', id);
      return HomeBanner.fromJson(await write.select(_columns).single());
    } on PostgrestException catch (error, stackTrace) {
      Error.throwWithStackTrace(
        CatalogSaveException('home banner', error),
        stackTrace,
      );
    }
  }
}
