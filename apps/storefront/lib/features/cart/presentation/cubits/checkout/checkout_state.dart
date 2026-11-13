part of 'checkout_cubit.dart';

@immutable
sealed class CheckoutState {
  final Coupon? coupon;

  const CheckoutState({this.coupon});

  bool get isBusy =>
      this is CheckoutApplyingCoupon ||
      this is CheckoutPreparingPayment ||
      this is CheckoutAwaitingPayment ||
      this is CheckoutSuccess;
}

final class CheckoutInitial extends CheckoutState {
  final UserAddress? address;

  const CheckoutInitial({this.address, super.coupon});
}

final class CheckoutApplyingCoupon extends CheckoutState {
  final UserAddress? address;

  const CheckoutApplyingCoupon({this.address, super.coupon});
}

final class CheckoutPreparingPayment extends CheckoutState {
  final UserAddress address;

  const CheckoutPreparingPayment({required this.address, super.coupon});
}

final class CheckoutAwaitingPayment extends CheckoutState {
  final UserAddress address;

  const CheckoutAwaitingPayment({required this.address, super.coupon});
}

final class CheckoutSuccess extends CheckoutState {
  final CheckoutReceipt receipt;

  const CheckoutSuccess(this.receipt);
}

final class CheckoutFailure extends CheckoutState {
  final String message;
  final UserAddress? address;

  const CheckoutFailure(this.message, {this.address, super.coupon});
}
