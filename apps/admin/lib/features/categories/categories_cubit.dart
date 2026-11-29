import 'package:admin/features/categories/categories_repository.dart';
import 'package:admin/state/catalog_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Category;
import 'package:lenvilo_logging/lenvilo_logging.dart';

final class CategoriesCubit extends Cubit<CatalogState<List<Category>>> {
  final CategoriesRepository _repository;

  CategoriesCubit(this._repository) : super(const CatalogState.initial());

  Future<void> load() async {
    if (!state.canLoad) return;
    emit(const CatalogState.loading());
    try {
      final categories = await _repository.load();
      if (!isClosed) emit(CatalogState.ready(categories));
    } catch (error, stackTrace) {
      log.e('Could not load categories', error: error, stackTrace: stackTrace);
      if (!isClosed) emit(const CatalogState.loadFailed());
    }
  }

  Future<Category?> save(String name, {int? id}) async {
    final previous = state;
    final current = previous.readyData;
    if (current == null) return null;
    emit(CatalogState.saving(current));

    try {
      final category = await _repository.save(name, id: id);
      if (!isClosed) {
        final categories = CategoriesRepository.sortedByName([
          for (final existing in current)
            if (existing.id != category.id) existing,
          category,
        ]);
        emit(CatalogState.ready(categories));
      }
      return category;
    } catch (error, stackTrace) {
      log.e(
        'Could not save the category',
        error: error,
        stackTrace: stackTrace,
      );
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
        final remaining = List<Category>.unmodifiable(
          current.where((category) => category.id != id),
        );
        emit(CatalogState.ready(remaining));
      }
      return true;
    } catch (error, stackTrace) {
      log.e(
        'Could not remove the category',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(previous);
      rethrow;
    }
  }
}
