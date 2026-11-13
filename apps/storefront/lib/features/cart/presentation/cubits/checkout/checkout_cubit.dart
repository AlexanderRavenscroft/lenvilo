import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/cart/domain/cart_exception.dart';
import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/cart/domain/cart_repository.dart';
import 'package:storefront/features/cart/domain/checkout_receipt.dart';
import 'package:storefront/features/cart/domain/coupon.dart';
import 'package:storefront/features/cart/domain/payment_exception.dart';
import 'package:storefront/features/cart/domain/payment_repository.dart';
import 'package:storefront/features/cart/presentation/cart_failure_message_mapper.dart';
import 'package:storefront/features/cart/presentation/payment_failure_message_mapper.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:storefront/utils/app_logger.dart';

part 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  final PaymentRepository _paymentRepository;
  final CartRepository _cartRepository;

  CheckoutCubit({
    required this._paymentRepository,
    required this._cartRepository,
  }) : super(const CheckoutInitial());

  void selectAddress(UserAddress? address) {
    if (isClosed || state.isBusy) return;
    emit(CheckoutInitial(address: address, coupon: state.coupon));
  }

  UserAddress? get _address => switch (state) {
    CheckoutInitial(:final address) => address,
    CheckoutApplyingCoupon(:final address) => address,
    CheckoutPreparingPayment(:final address) => address,
    CheckoutAwaitingPayment(:final address) => address,
    CheckoutSuccess(:final receipt) => receipt.shippingAddress,
    CheckoutFailure(:final address) => address,
  };

  Future<void> applyCoupon(String code, List<CartItem> items) async {
    if (isClosed || state.isBusy) return;
    final address = _address;
    final previous = state.coupon;
    emit(CheckoutApplyingCoupon(address: address, coupon: previous));
    try {
      final coupon = await _cartRepository.getCoupon(code);
      if (isClosed) return;
      if (coupon == null ||
          !items.any((item) => item.product.id == coupon.productId)) {
        emit(
          CheckoutFailure(
            coupon == null
                ? 'This coupon code is not valid.'
                : 'This coupon applies to a product that is not in your cart.',
            address: address,
            coupon: previous,
          ),
        );
        return;
      }
      emit(CheckoutInitial(address: address, coupon: coupon));
    } on CartException catch (error) {
      if (!isClosed) {
        emit(
          CheckoutFailure(
            CartFailureMessageMapper.forCoupon(error.code),
            address: address,
            coupon: previous,
          ),
        );
      }
    }
  }

  void removeCoupon() {
    if (isClosed || state.isBusy) return;
    emit(CheckoutInitial(address: _address));
  }

  Future<void> pay(List<CartItem> cartItems) async {
    if (isClosed || state.isBusy || cartItems.isEmpty) return;
    final address = _address;
    final coupon = state.coupon;
    if (address == null) {
      emit(
        CheckoutFailure(
          'Add a shipping address in Profile settings before paying.',
          coupon: coupon,
        ),
      );
      return;
    }
    final items = List<CartItem>.unmodifiable(cartItems);
    if (coupon != null &&
        !items.any((item) => item.product.id == coupon.productId)) {
      emit(
        CheckoutFailure(
          'The coupon product is no longer in your cart.',
          address: address,
        ),
      );
      return;
    }
    final discount = coupon?.discountMinor(items) ?? 0;
    final totals = CheckoutTotals(
      subtotalMinor: items.fold(0, (sum, item) => sum + item.totalPriceMinor),
      discountMinor: discount,
    );
    emit(CheckoutPreparingPayment(address: address, coupon: coupon));
    try {
      final payment = await _paymentRepository.pay(
        amountMinor: totals.totalMinor,
        couponCode: coupon?.code,
        onPaymentSheetReady: () {
          if (!isClosed) {
            emit(CheckoutAwaitingPayment(address: address, coupon: coupon));
          }
        },
      );
      if (isClosed) return;
      if (payment == null) {
        emit(CheckoutInitial(address: address, coupon: coupon));
        return;
      }
      emit(
        CheckoutSuccess(
          CheckoutReceipt(
            paymentId: payment.id,
            paidAt: DateTime.now(),
            items: items,
            shippingAddress: address,
            totalMinor: payment.amountMinor,
            currency: payment.currency,
            couponCode: coupon?.code,
            discountMinor: discount,
            shippingMinor: totals.shippingMinor,
            taxMinor: totals.taxMinor,
          ),
        ),
      );
    } on PaymentException catch (error) {
      if (!isClosed) {
        emit(
          CheckoutFailure(
            PaymentFailureMessageMapper.forPayment(error.code),
            address: address,
            coupon: coupon,
          ),
        );
      }
    } catch (error, stackTrace) {
      log.e(
        'Unexpected checkout failure (${error.runtimeType})',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) {
        emit(
          CheckoutFailure(
            'Could not complete payment. Please try again.',
            address: address,
            coupon: coupon,
          ),
        );
      }
    }
  }
}
