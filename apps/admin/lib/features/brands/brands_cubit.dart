import 'package:admin/features/brands/brand_draft.dart';
import 'package:admin/features/brands/brands_repository.dart';
import 'package:admin/state/catalog_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Brand;
import 'package:lenvilo_logging/lenvilo_logging.dart';

final class BrandsCubit extends Cubit<CatalogState<List<Brand>>> {
  final BrandsRepository _repository;

  BrandsCubit(this._repository) : super(const CatalogState.initial());

  Future<void> load() async {
    if (!state.canLoad) return;
    emit(const CatalogState.loading());
    try {
      final brands = await _repository.load();
      if (!isClosed) emit(CatalogState.ready(brands));
    } catch (error, stackTrace) {
      log.e('Could not load brands', error: error, stackTrace: stackTrace);
      if (!isClosed) emit(const CatalogState.loadFailed());
    }
  }

  Future<Brand?> save(BrandDraft draft, {int? id}) async {
    final previous = state;
    final current = previous.readyData;
    if (current == null) return null;
    emit(CatalogState.saving(current));

    try {
      final brand = await _repository.save(draft, id: id);
      if (!isClosed) {
        final brands = BrandsRepository.sortedByName([
          for (final existing in current)
            if (existing.id != brand.id) existing,
          brand,
        ]);
        emit(CatalogState.ready(brands));
      }
      return brand;
    } catch (error, stackTrace) {
      log.e('Could not save the brand', error: error, stackTrace: stackTrace);
      if (!isClosed) emit(previous);
      rethrow;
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
        final remaining = List<Brand>.unmodifiable(
          current.where((brand) => brand.id != id),
        );
        emit(CatalogState.ready(remaining));
      }
      return true;
    } catch (error, stackTrace) {
      log.e('Could not remove the brand', error: error, stackTrace: stackTrace);
      if (!isClosed) emit(previous);
      rethrow;
    }
  }
}
