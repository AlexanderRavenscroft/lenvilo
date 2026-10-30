import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/auth/domain/auth_repository.dart';
import 'package:storefront/features/auth/domain/auth_user.dart';
import 'package:storefront/features/store/domain/product.dart';
import 'package:storefront/features/store/domain/store_exception.dart';
import 'package:storefront/features/store/domain/store_repository.dart';
import 'package:storefront/utils/app_logger.dart';

part 'wishlist_state.dart';

class WishlistCubit extends Cubit<WishlistState> {
  final StoreRepository _storeRepository;
  StreamSubscription<AuthUser?>? _authSubscription;
  String? _userId;

  WishlistCubit({
    required this._storeRepository,
    required AuthRepository authRepository,
  }) : super(WishlistLoaded(const [])) {
    _authSubscription = authRepository
        .watchUser()
        .distinct((previous, next) => previous?.id == next?.id)
        .listen(
          _onUserChanged,
          onError: (Object error, StackTrace stackTrace) {
            log.e(
              'Wishlist auth stream failed',
              error: error,
              stackTrace: stackTrace,
            );
            _onUserChanged(null);
          },
        );
  }

  Future<void> loadProducts() async {
    final userId = _userId;
    if (isClosed ||
        userId == null ||
        state is WishlistLoading ||
        state is WishlistSaving) {
      return;
    }
    emit(const WishlistLoading());
    try {
      final products = await _storeRepository.getWishlistProducts(userId);
      if (isClosed || _userId != userId) return;
      emit(WishlistLoaded(products));
    } catch (error, stackTrace) {
      if (isClosed || _userId != userId) return;
      emit(WishlistFailure(_failureCode(error, stackTrace)));
    }
  }

  Future<StoreExceptionCode?> toggleProduct(Product product) async {
    final userId = _userId;
    final products = switch (state) {
      WishlistLoaded(:final products) => products,
      WishlistFailure(:final products) => products,
      _ => null,
    };
    if (isClosed || userId == null || products == null) {
      return null;
    }
    final wasSaved = products.any((item) => item.id == product.id);
    emit(WishlistSaving(products));
    try {
      if (wasSaved) {
        await _storeRepository.removeFromWishlist(userId, product.id);
      } else {
        await _storeRepository.addToWishlist(userId, product.id);
      }
      if (isClosed || _userId != userId) return null;
      emit(
        WishlistLoaded(
          wasSaved
              ? products.where((item) => item.id != product.id).toList()
              : [product, ...products],
        ),
      );
    } catch (error, stackTrace) {
      if (isClosed || _userId != userId) return null;
      final code = _failureCode(error, stackTrace);
      emit(WishlistFailure(code, products: products));
      return code;
    }
    return null;
  }

  void _onUserChanged(AuthUser? user) {
    if (isClosed) return;
    _userId = user?.id;
    emit(WishlistLoaded(const []));
    if (user != null) unawaited(loadProducts());
  }

  StoreExceptionCode _failureCode(Object error, StackTrace stackTrace) {
    if (error is StoreException) return error.code;
    log.e('Wishlist request failed', error: error, stackTrace: stackTrace);
    return StoreExceptionCode.unknown;
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    await super.close();
  }
}
