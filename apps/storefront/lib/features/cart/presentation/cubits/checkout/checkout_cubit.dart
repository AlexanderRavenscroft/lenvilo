import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Coupon;
import 'package:lenvilo_logging/lenvilo_logging.dart';
import 'package:storefront/features/cart/domain/cart_exception.dart';
import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/cart/domain/cart_repository.dart';
import 'package:storefront/features/cart/domain/checkout_receipt.dart';
import 'package:storefront/features/cart/domain/checkout_totals.dart';
import 'package:storefront/features/cart/domain/payment_exception.dart';
import 'package:storefront/features/cart/domain/payment_repository.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';

part 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  final PaymentRepository _paymentRepository;
  final CartRepository _cartRepository;

  CheckoutCubit({
    required this._paymentRepository,
    required this._cartRepository,
  }) : super(const CheckoutReady());

  void selectAddress(UserAddress? address) {
    if (isClosed || state.isBusy) return;
    emit(CheckoutReady(address: address, coupon: state.coupon));
  }

  Future<void> applyCoupon(String code, List<CartItem> items) async {
    if (isClosed || state.isBusy) return;
    final address = state.address;
    final previousCoupon = state.coupon;
    emit(CheckoutApplyingCoupon(address: address, coupon: previousCoupon));
    try {
      final coupon = await _cartRepository.getCoupon(code);
      if (isClosed) return;
      if (coupon == null ||
          !items.any((item) => item.product.id == coupon.productId)) {
        emit(
          CheckoutFailure(
            coupon == null
                ? CheckoutValidationCode.invalidCoupon
                : CheckoutValidationCode.couponProductMissing,
            address: address,
            coupon: previousCoupon,
          ),
        );
        return;
      }
      emit(CheckoutReady(address: address, coupon: coupon));
    } on CartException catch (error) {
      if (!isClosed) {
        emit(CheckoutFailure(error, address: address, coupon: previousCoupon));
      }
    }
  }

  void removeCoupon() {
    if (isClosed || state.isBusy) return;
    emit(CheckoutReady(address: state.address));
  }

  Future<void> pay(List<CartItem> cartItems) async {
    if (isClosed || state.isBusy || cartItems.isEmpty) return;
    final address = state.address;
    final addressId = address?.id;
    final coupon = state.coupon;
    if (address == null || addressId == null || addressId.isEmpty) {
      emit(
        CheckoutFailure(
          CheckoutValidationCode.missingShippingAddress,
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
          CheckoutValidationCode.couponProductRemoved,
          address: address,
        ),
      );
      return;
    }
    final totals = CheckoutTotals.fromItems(items, coupon: coupon);
    emit(CheckoutPreparingPayment(address: address, coupon: coupon));
    try {
      final payment = await _paymentRepository.pay(
        expectedAmountMinor: totals.totalMinor,
        addressId: addressId,
        couponCode: coupon?.code,
        onPaymentSheetReady: () {
          if (!isClosed) {
            emit(CheckoutAwaitingPayment(address: address, coupon: coupon));
          }
        },
      );
      if (isClosed) return;
      if (payment == null) {
        emit(CheckoutReady(address: address, coupon: coupon));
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
            discountMinor: totals.discountMinor,
            shippingMinor: totals.shippingMinor,
            taxMinor: totals.taxMinor,
          ),
        ),
      );
    } on PaymentException catch (error) {
      if (!isClosed) {
        emit(CheckoutFailure(error, address: address, coupon: coupon));
      }
    } catch (error, stackTrace) {
      log.e(
        'Unexpected checkout failure (${error.runtimeType})',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) {
        emit(
          CheckoutFailure.unexpectedPayment(address: address, coupon: coupon),
        );
      }
    }
  }
}
