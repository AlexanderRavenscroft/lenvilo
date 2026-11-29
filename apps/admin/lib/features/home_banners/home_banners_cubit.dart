import 'package:admin/features/home_banners/home_banner_draft.dart';
import 'package:admin/features/home_banners/home_banners_repository.dart';
import 'package:admin/state/catalog_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show HomeBanner;
import 'package:lenvilo_logging/lenvilo_logging.dart';

final class HomeBannersCubit extends Cubit<CatalogState<List<HomeBanner>>> {
  final HomeBannersRepository _repository;

  HomeBannersCubit(this._repository) : super(const CatalogState.initial());

  Future<void> load() async {
    if (!state.canLoad) return;
    emit(const CatalogState.loading());
    try {
      final banners = await _repository.load();
      if (!isClosed) emit(CatalogState.ready(banners));
    } catch (error, stackTrace) {
      log.e(
        'Could not load home banners',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(const CatalogState.loadFailed());
    }
  }

  Future<bool> remove(int id) async {
    final previous = state;
    final current = previous.readyData;
    if (current == null) return false;
    emit(CatalogState.removing(current));

    try {
      await _repository.remove(id);
      if (!isClosed) {
        final remaining = List<HomeBanner>.unmodifiable(
          current.where((banner) => banner.id != id),
        );
        emit(CatalogState.ready(remaining));
      }
      return true;
    } catch (error, stackTrace) {
      log.e(
        'Could not remove the banner',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(previous);
      rethrow;
    }
  }

  Future<HomeBanner?> save(HomeBannerDraft draft, {int? id}) async {
    final previous = state;
    final current = previous.readyData;
    if (current == null) return null;
    emit(CatalogState.saving(current));

    try {
      final banner = await _repository.save(draft, id: id);
      if (!isClosed) {
        emit(
          CatalogState.ready(
            List<HomeBanner>.unmodifiable([
              if (id == null) banner,
              for (final existing in current)
                existing.id == banner.id ? banner : existing,
            ]),
          ),
        );
      }
      return banner;
    } catch (error, stackTrace) {
      log.e(
        'Could not save the home banner',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(previous);
      rethrow;
    }
  }
}
