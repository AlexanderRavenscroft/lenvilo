import 'package:storefront/features/cart/domain/payment_exception.dart';

abstract final class PaymentFailureMessageMapper {
  static String forPayment(PaymentExceptionCode code) => switch (code) {
    PaymentExceptionCode.cartTotalChanged =>
      'Your cart total changed. Refresh the cart before paying.',
    PaymentExceptionCode.paymentFailed => 'Payment failed. Please try again.',
    PaymentExceptionCode.startFailed =>
      'Could not start payment. Please try again.',
    PaymentExceptionCode.timeout =>
      'Payment took too long to start. Please try again.',
  };
}
