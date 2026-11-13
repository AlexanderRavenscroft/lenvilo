import 'package:storefront/features/cart/domain/cart_exception.dart';

abstract final class CartFailureMessageMapper {
  static String forCoupon(CartExceptionCode code) =>
      _message(code, 'Could not check the coupon. Please try again.');

  static String forLoad(CartExceptionCode code) =>
      _message(code, 'Could not load your cart. Please try again.');

  static String forUpdate(CartExceptionCode code) =>
      _message(code, 'Could not update your cart. Please try again.');

  static String _message(CartExceptionCode code, String fallback) =>
      switch (code) {
        CartExceptionCode.network =>
          'Check your internet connection and try again.',
        CartExceptionCode.unauthenticated => 'Please sign in again.',
        CartExceptionCode.permissionDenied =>
          'You do not have permission to access this cart.',
        CartExceptionCode.unknown => fallback,
      };
}
