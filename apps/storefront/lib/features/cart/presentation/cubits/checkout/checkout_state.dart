part of 'checkout_cubit.dart';

@immutable
sealed class CheckoutState {
  const CheckoutState();

  bool get isBusy =>
      this is CheckoutPreparingPayment ||
      this is CheckoutAwaitingPayment ||
      this is CheckoutSuccess;
}

final class CheckoutInitial extends CheckoutState {
  final UserAddress? address;

  const CheckoutInitial({this.address});
}

final class CheckoutPreparingPayment extends CheckoutState {
  final UserAddress address;

  const CheckoutPreparingPayment({required this.address});
}

final class CheckoutAwaitingPayment extends CheckoutState {
  final UserAddress address;

  const CheckoutAwaitingPayment({required this.address});
}

final class CheckoutSuccess extends CheckoutState {
  final CheckoutReceipt receipt;

  const CheckoutSuccess(this.receipt);
}

final class CheckoutFailure extends CheckoutState {
  final String message;
  final UserAddress? address;

  const CheckoutFailure(this.message, {this.address});
}
