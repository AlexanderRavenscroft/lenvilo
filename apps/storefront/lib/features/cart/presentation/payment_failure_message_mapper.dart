import 'package:storefront/features/cart/domain/payment_exception.dart';

abstract final class PaymentFailureMessageMapper {
  static String forPayment(PaymentExceptionCode code) => switch (code) {
    PaymentExceptionCode.cartTotalChanged =>
      'Your cart or coupon changed. Refresh the cart and reapply your coupon.',
    PaymentExceptionCode.paymentFailed => 'Payment failed. Please try again.',
    PaymentExceptionCode.startFailed =>
      'Could not start payment. Please try again.',
    PaymentExceptionCode.timeout =>
      'Payment took too long to start. Please try again.',
    PaymentExceptionCode.invalidCoupon => 'This coupon is no longer valid for your cart. Remove it or apply another code.',
    PaymentExceptionCode.amountOutOfRange => 'The payment total must be between \$0.50 and \$999,999.99 after discounts.',
  };
}
