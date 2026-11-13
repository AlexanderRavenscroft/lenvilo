enum PaymentExceptionCode {
  cartTotalChanged,
  paymentFailed,
  startFailed,
  timeout,
  invalidCoupon,
  amountOutOfRange,
}

final class PaymentException implements Exception {
  final PaymentExceptionCode code;

  const PaymentException(this.code);
}
