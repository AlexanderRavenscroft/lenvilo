import 'package:admin/features/brands/brand_draft.dart';
import 'package:admin/features/brands/brands_repository.dart';
import 'package:admin/features/brands/cubits/brand/brands_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Brand;
import 'package:lenvilo_logging/lenvilo_logging.dart';

final class BrandsCubit extends Cubit<BrandsState> {
  final BrandsRepository _repository;

  BrandsCubit(this._repository) : super(const BrandsInitial());

  Future<void> load() async {
    if (state is! BrandsInitial && state is! BrandsLoadFailed) return;
    emit(const BrandsLoading());
    try {
      final brands = await _repository.load();
      if (!isClosed) emit(BrandsLoaded(_sorted(brands)));
    } catch (error, stackTrace) {
      log.e('Could not load brands', error: error, stackTrace: stackTrace);
      if (!isClosed) emit(const BrandsLoadFailed());
    }
  }

  Future<Brand?> save(BrandDraft draft, {int? id}) async {
    final previous = state;
    if (previous is! BrandsLoaded) return null;
    emit(BrandsSaving(previous.brands));

    try {
      final brand = await _repository.save(draft, id: id);
      if (!isClosed) {
        final brands = _sorted([
          for (final existing in previous.brands)
            if (existing.id != brand.id) existing,
          brand,
        ]);
        emit(BrandsLoaded(brands));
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
    if (previous is! BrandsLoaded) return false;
    emit(BrandsRemoving(previous.brands));

    try {
      await _repository.remove(id);
      if (!isClosed) {
        final remaining = List<Brand>.unmodifiable(
          previous.brands.where((brand) => brand.id != id),
        );
        emit(BrandsLoaded(remaining));
      }
      return true;
    } catch (error, stackTrace) {
      log.e('Could not remove the brand', error: error, stackTrace: stackTrace);
      if (!isClosed) emit(previous);
      rethrow;
    }
  }

  List<Brand> _sorted(List<Brand> brands) {
    final sorted = brands.toList();
    sorted.sort((a, b) {
      final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return byName == 0 ? a.id.compareTo(b.id) : byName;
    });
    return List<Brand>.unmodifiable(sorted);
  }
}
