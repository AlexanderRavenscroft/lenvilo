import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/store/domain/product.dart';
import 'package:storefront/features/store/domain/store_exception.dart';
import 'package:storefront/features/store/domain/store_repository.dart';
import 'package:storefront/utils/app_logger.dart';

part 'product_list_state.dart';

class ProductListCubit extends Cubit<ProductListState> {
  final StoreRepository _storeRepository;
  final int _limit;

  ProductListCubit({required this._storeRepository, this._limit = 6})
    : super(const ProductListInitial()) {
    loadProducts();
  }

  Future<void> loadProducts() => _loadProducts(state.selectedCategoryId);

  Future<void> selectCategory(int? categoryId) async {
    if (isClosed || categoryId == state.selectedCategoryId) return;
    await _loadProducts(categoryId);
  }

  Future<void> _loadProducts(int? categoryId) async {
    if (isClosed) return;
    emit(ProductListLoading(selectedCategoryId: categoryId));

    try {
      final products = await _storeRepository.getProducts(
        limit: _limit,
        categoryId: categoryId,
      );
      if (isClosed) return;
      emit(ProductListLoaded(products, selectedCategoryId: categoryId));
    } catch (error, stackTrace) {
      if (isClosed) return;
      if (error is! StoreException) {
        log.e('Product list load failed', error: error, stackTrace: stackTrace);
      }
      emit(
        ProductListFailure(
          error is StoreException ? error.code : StoreExceptionCode.unknown,
          selectedCategoryId: categoryId,
        ),
      );
    }
  }
}
