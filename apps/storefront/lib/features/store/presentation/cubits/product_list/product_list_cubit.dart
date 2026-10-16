import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/store/domain/product.dart';
import 'package:storefront/features/store/domain/store_exception.dart';
import 'package:storefront/features/store/domain/store_repository.dart';
import 'package:storefront/utils/app_logger.dart';

part 'product_list_state.dart';

class ProductListCubit extends Cubit<ProductListState> {
  final StoreRepository _storeRepository;

  ProductListCubit({required this._storeRepository})
    : super(const ProductListInitial()) {
    loadProducts();
  }

  Future<void> loadProducts() async {
    if (isClosed || state is ProductListLoading) return;
    emit(const ProductListLoading());

    try {
      final products = await _storeRepository.getProducts();
      if (isClosed) return;
      emit(ProductListLoaded(products));
    } catch (error, stackTrace) {
      if (error is! StoreException) {
        log.e('Product list load failed', error: error, stackTrace: stackTrace);
      }
      if (isClosed) return;
      emit(
        ProductListFailure(
          error is StoreException ? error.code : StoreExceptionCode.unknown,
        ),
      );
    }
  }
}
