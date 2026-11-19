import 'package:storefront/features/cart/domain/payment_exception.dart';
import 'package:storefront/l10n/app_localizations.dart';

abstract final class PaymentFailureMessageMapper {
  static String forPayment(AppLocalizations l10n, PaymentExceptionCode code) =>
      switch (code) {
        PaymentExceptionCode.cartTotalChanged => l10n.cartChangedBeforePayment,
        PaymentExceptionCode.paymentFailed => l10n.paymentFailed,
        PaymentExceptionCode.startFailed => l10n.paymentStartFailed,
        PaymentExceptionCode.timeout => l10n.paymentStartTimedOut,
        PaymentExceptionCode.invalidCoupon => l10n.paymentInvalidCoupon,
        PaymentExceptionCode.amountOutOfRange => l10n.paymentAmountOutOfRange,
      };
}
