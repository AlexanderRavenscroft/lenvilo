import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/auth/domain/auth_repository.dart';
import 'package:storefront/features/auth/domain/auth_user.dart';
import 'package:storefront/features/cart/domain/cart_exception.dart';
import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/cart/domain/cart_repository.dart';
import 'package:storefront/features/store/domain/product.dart';
import 'package:storefront/utils/app_logger.dart';

part 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartRepository _cartRepository;
  StreamSubscription<AuthUser?>? _authSubscription;
  String? _userId;

  CartCubit({
    required this._cartRepository,
    required AuthRepository authRepository,
  }) : super(CartLoaded(const [])) {
    _authSubscription = authRepository
        .watchUser()
        .distinct((previous, next) => previous?.id == next?.id)
        .listen(
          _onUserChanged,
          onError: (Object error, StackTrace stackTrace) {
            log.e(
              'Cart auth stream failed',
              error: error,
              stackTrace: stackTrace,
            );
            _onUserChanged(null);
          },
        );
  }

  Future<void> loadItems() async {
    final userId = _userId;
    if (isClosed ||
        userId == null ||
        state is CartLoading ||
        state is CartSaving) {
      return;
    }
    final previousItems = state.items;
    emit(CartLoading(previousItems));
    try {
      final items = await _cartRepository.getItems(userId);
      if (isClosed || _userId != userId) return;
      emit(CartLoaded(items));
    } catch (error, stackTrace) {
      if (isClosed || _userId != userId) return;
      emit(
        CartFailure(
          _failureCode(error, stackTrace),
          items: previousItems.isEmpty ? null : previousItems,
        ),
      );
    }
  }

  Future<bool> addProduct(Product product, {int quantity = 1}) =>
      setQuantity(product.id, state.quantityOf(product.id) + quantity);

  Future<bool> setQuantity(int productId, int quantity) async {
    if (quantity <= 0) return removeProduct(productId);
    final userId = _userId;
    final items = _editableItems;
    if (isClosed || userId == null || items == null) return false;

    emit(CartSaving(items));
    try {
      final savedItem = await _cartRepository.setQuantity(
        userId,
        productId,
        quantity,
      );
      if (isClosed || _userId != userId) return false;

      final updatedItems = [...items];
      final index = updatedItems.indexWhere(
        (item) => item.product.id == productId,
      );
      if (index == -1) {
        updatedItems.add(savedItem);
      } else {
        updatedItems[index] = savedItem;
      }
      emit(CartLoaded(updatedItems));
      return true;
    } catch (error, stackTrace) {
      if (isClosed || _userId != userId) return false;
      emit(CartFailure(_failureCode(error, stackTrace), items: items));
      return false;
    }
  }

  Future<bool> removeProduct(int productId) async {
    final userId = _userId;
    final items = _editableItems;
    if (isClosed || userId == null || items == null) return false;
    emit(CartSaving(items));
    try {
      await _cartRepository.removeProduct(userId, productId);
      if (isClosed || _userId != userId) return false;
      emit(
        CartLoaded(
          items.where((item) => item.product.id != productId).toList(),
        ),
      );
      return true;
    } catch (error, stackTrace) {
      if (isClosed || _userId != userId) return false;
      emit(CartFailure(_failureCode(error, stackTrace), items: items));
      return false;
    }
  }

  Future<bool> removePurchasedItems(List<CartItem> purchasedItems) async {
    final userId = _userId;
    if (isClosed || userId == null) return false;
    final productIds = purchasedItems.map((item) => item.product.id).toList();
    try {
      await _cartRepository
          .removeProducts(userId, productIds)
          .timeout(const Duration(seconds: 15));
      if (isClosed || _userId != userId) return false;
      emit(
        CartLoaded(
          state.items
              .where((item) => !productIds.contains(item.product.id))
              .toList(),
        ),
      );
      return true;
    } catch (error, stackTrace) {
      log.e(
        'Could not clear purchased cart items',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  List<CartItem>? get _editableItems => switch (state) {
    CartLoaded(:final items) => items,
    CartFailure(:final previousItems) => previousItems,
    _ => null,
  };

  void _onUserChanged(AuthUser? user) {
    if (isClosed) return;
    _userId = user?.id;
    emit(CartLoaded(const []));
    if (user != null) unawaited(loadItems());
  }

  CartExceptionCode _failureCode(Object error, StackTrace stackTrace) {
    if (error is CartException) return error.code;
    log.e('Cart request failed', error: error, stackTrace: stackTrace);
    return CartExceptionCode.unknown;
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    await super.close();
  }
}
