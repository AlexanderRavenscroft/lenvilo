import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Category;
import 'package:storefront/features/store/domain/store_exception.dart';
import 'package:storefront/features/store/domain/store_repository.dart';
import 'package:lenvilo_logging/lenvilo_logging.dart';

part 'categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  final StoreRepository _storeRepository;

  CategoriesCubit({required this._storeRepository})
    : super(const CategoriesLoading()) {
    _fetchCategories();
  }

  Future<void> loadCategories() async {
    if (isClosed || state is CategoriesLoading) return;
    emit(const CategoriesLoading());
    await _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final categories = await _storeRepository.getCategories();
      if (isClosed) return;
      emit(CategoriesLoaded(categories));
    } catch (error, stackTrace) {
      if (isClosed) return;
      if (error is! StoreException) {
        log.e('Categories load failed', error: error, stackTrace: stackTrace);
      }
      emit(
        CategoriesFailure(
          error is StoreException ? error.code : StoreExceptionCode.unknown,
        ),
      );
    }
  }
}
