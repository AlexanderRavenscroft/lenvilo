import 'package:storefront/features/cart/domain/cart_exception.dart';
import 'package:storefront/features/cart/domain/payment_exception.dart';
import 'package:storefront/features/cart/presentation/cubits/checkout/checkout_cubit.dart';
import 'package:storefront/l10n/app_localizations.dart';

abstract final class CheckoutFailureMessageMapper {
  static String forCheckout(
    AppLocalizations l10n,
    Object? reason,
  ) => switch (reason) {
    final CheckoutValidationCode code => switch (code) {
      CheckoutValidationCode.invalidCoupon => l10n.invalidCouponCode,
      CheckoutValidationCode.couponProductMissing => l10n.couponProductMissing,
      CheckoutValidationCode.couponProductRemoved => l10n.couponProductRemoved,
      CheckoutValidationCode.missingShippingAddress =>
        l10n.missingShippingAddress,
    },
    CartException(:final code) => switch (code) {
      CartExceptionCode.network => l10n.networkErrorRetry,
      CartExceptionCode.unauthenticated => l10n.signInAgain,
      CartExceptionCode.permissionDenied => l10n.cartAccessDenied,
      CartExceptionCode.unknown => l10n.couponCheckFailed,
    },
    PaymentException(:final code) => switch (code) {
      PaymentExceptionCode.cartTotalChanged => l10n.cartChangedBeforePayment,
      PaymentExceptionCode.paymentFailed => l10n.paymentFailed,
      PaymentExceptionCode.startFailed => l10n.paymentStartFailed,
      PaymentExceptionCode.timeout => l10n.paymentStartTimedOut,
      PaymentExceptionCode.invalidCoupon => l10n.paymentInvalidCoupon,
      PaymentExceptionCode.amountOutOfRange => l10n.paymentAmountOutOfRange,
    },
    _ => l10n.paymentCompletionFailed,
  };
}
