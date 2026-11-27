part of 'checkout_cubit.dart';

@immutable
sealed class CheckoutState {
  final UserAddress? address;
  final Coupon? coupon;

  const CheckoutState({this.address, this.coupon});

  bool get isBusy => this is! CheckoutReady && this is! CheckoutFailure;
}

final class CheckoutReady extends CheckoutState {
  const CheckoutReady({super.address, super.coupon});
}

final class CheckoutApplyingCoupon extends CheckoutState {
  const CheckoutApplyingCoupon({super.address, super.coupon});
}

final class CheckoutPreparingPayment extends CheckoutState {
  const CheckoutPreparingPayment({
    required UserAddress super.address,
    super.coupon,
  });
}

final class CheckoutAwaitingPayment extends CheckoutState {
  const CheckoutAwaitingPayment({
    required UserAddress super.address,
    super.coupon,
  });
}

final class CheckoutSuccess extends CheckoutState {
  final CheckoutReceipt receipt;

  const CheckoutSuccess(this.receipt);
}

enum CheckoutValidationCode {
  invalidCoupon,
  couponProductMissing,
  couponProductRemoved,
  missingShippingAddress,
}

final class CheckoutFailure extends CheckoutState {
  final Object? reason;

  const CheckoutFailure(Object this.reason, {super.address, super.coupon});

  const CheckoutFailure.unexpectedPayment({super.address, super.coupon})
    : reason = null;
}
