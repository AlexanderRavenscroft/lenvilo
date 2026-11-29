import 'package:admin/data/catalog_removal.dart';
import 'package:admin/data/catalog_saving.dart';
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
    final rows = await _client
        .from('home_banners')
        .select(_columns)
        .order('id', ascending: false);
    return List<HomeBanner>.unmodifiable(rows.map(HomeBanner.fromJson));
  }

  Future<HomeBanner> save(HomeBannerDraft draft, {int? id}) {
    final table = _client.from('home_banners');
    final values = {
      'title': draft.title,
      'description': draft.description,
      'image_url': draft.imageUrl,
    };
    return saveCatalogRow('home banner', () async {
      final write = id == null
          ? table.insert(values)
          : table.update(values).eq('id', id);
      return HomeBanner.fromJson(await write.select(_columns).single());
    });
  }
}
