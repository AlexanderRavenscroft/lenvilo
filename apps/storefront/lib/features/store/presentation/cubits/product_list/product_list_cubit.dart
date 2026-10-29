import 'dart:async';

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
  Timer? _searchDebounce;

  ProductListCubit({required this._storeRepository, this._limit = 6})
    : super(const ProductListInitial());

  Future<void> loadProducts() => _loadProducts(state.selectedCategoryId);

  Future<void> selectCategory(int? categoryId) async {
    if (isClosed || categoryId == state.selectedCategoryId) return;
    await _loadProducts(categoryId);
  }

  void searchProducts(String value) {
    final query = value.trim();
    if (isClosed || query == state.searchQuery) return;
    _searchDebounce?.cancel();
    emit(
      ProductListLoading(
        selectedCategoryId: state.selectedCategoryId,
        searchQuery: query,
      ),
    );
    if (query.isEmpty) {
      loadProducts();
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 300), loadProducts);
  }

  Future<void> loadLatestProducts() async {
    if (isClosed) return;
    _searchDebounce?.cancel();
    emit(const ProductListLoading());

    try {
      final products = await _storeRepository.getLatestProducts(limit: _limit);
      if (isClosed) return;
      emit(ProductListLoaded(products));
    } catch (error, stackTrace) {
      if (isClosed) return;
      if (error is! StoreException) {
        log.e('Product list load failed', error: error, stackTrace: stackTrace);
      }
      emit(
        ProductListFailure(
          error is StoreException ? error.code : StoreExceptionCode.unknown,
        ),
      );
    }
  }

  Future<void> _loadProducts(int? categoryId) async {
    if (isClosed) return;
    _searchDebounce?.cancel();
    final query = state.searchQuery;
    emit(
      ProductListLoading(selectedCategoryId: categoryId, searchQuery: query),
    );

    try {
      final products = await _storeRepository.getProducts(
        limit: _limit,
        categoryId: categoryId,
        searchQuery: query,
      );
      if (isClosed) return;
      emit(
        ProductListLoaded(
          products,
          selectedCategoryId: categoryId,
          searchQuery: query,
        ),
      );
    } catch (error, stackTrace) {
      if (isClosed) return;
      if (error is! StoreException) {
        log.e('Product list load failed', error: error, stackTrace: stackTrace);
      }
      emit(
        ProductListFailure(
          error is StoreException ? error.code : StoreExceptionCode.unknown,
          selectedCategoryId: categoryId,
          searchQuery: query,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}
