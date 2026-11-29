import 'package:admin/features/categories/categories_repository.dart';
import 'package:admin/features/categories/cubits/categories_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Category;
import 'package:lenvilo_logging/lenvilo_logging.dart';

final class CategoriesCubit extends Cubit<CategoriesState> {
  final CategoriesRepository _repository;

  CategoriesCubit(this._repository) : super(const CategoriesInitial());

  Future<void> load() async {
    if (state is! CategoriesInitial && state is! CategoriesLoadFailed) return;
    emit(const CategoriesLoading());
    try {
      final categories = await _repository.load();
      if (!isClosed) emit(CategoriesLoaded(_sorted(categories)));
    } catch (error, stackTrace) {
      log.e('Could not load categories', error: error, stackTrace: stackTrace);
      if (!isClosed) emit(const CategoriesLoadFailed());
    }
  }

  Future<Category?> save(String name, {int? id}) async {
    final previous = state;
    if (previous is! CategoriesLoaded) return null;
    emit(CategoriesSaving(previous.categories));

    try {
      final category = await _repository.save(name, id: id);
      if (!isClosed) {
        final categories = _sorted([
          for (final existing in previous.categories)
            if (existing.id != category.id) existing,
          category,
        ]);
        emit(CategoriesLoaded(categories));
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
    if (previous is! CategoriesLoaded) return false;
    emit(CategoriesRemoving(previous.categories));

    try {
      await _repository.remove(id);
      if (!isClosed) {
        final remaining = List<Category>.unmodifiable(
          previous.categories.where((category) => category.id != id),
        );
        emit(CategoriesLoaded(remaining));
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

  List<Category> _sorted(List<Category> categories) {
    final sorted = categories.toList();
    sorted.sort((a, b) {
      final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return byName == 0 ? a.id.compareTo(b.id) : byName;
    });
    return List<Category>.unmodifiable(sorted);
  }
}
