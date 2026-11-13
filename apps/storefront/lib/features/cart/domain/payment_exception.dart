enum PaymentExceptionCode {
  cartTotalChanged,
  paymentFailed,
  startFailed,
  timeout,
}

final class PaymentException implements Exception {
  final PaymentExceptionCode code;

  const PaymentException(this.code);
}
