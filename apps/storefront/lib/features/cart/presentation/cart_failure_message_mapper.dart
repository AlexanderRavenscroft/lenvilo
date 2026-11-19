import 'package:storefront/features/cart/domain/cart_exception.dart';
import 'package:storefront/l10n/app_localizations.dart';

abstract final class CartFailureMessageMapper {
  static String forCoupon(AppLocalizations l10n, CartExceptionCode code) =>
      _message(l10n, code, l10n.couponCheckFailed);

  static String forLoad(AppLocalizations l10n, CartExceptionCode code) =>
      _message(l10n, code, l10n.cartLoadFailed);

  static String forUpdate(AppLocalizations l10n, CartExceptionCode code) =>
      _message(l10n, code, l10n.cartUpdateFailed);

  static String _message(
    AppLocalizations l10n,
    CartExceptionCode code,
    String fallback,
  ) => switch (code) {
    CartExceptionCode.network => l10n.networkErrorRetry,
    CartExceptionCode.unauthenticated => l10n.signInAgain,
    CartExceptionCode.permissionDenied => l10n.cartAccessDenied,
    CartExceptionCode.unknown => fallback,
  };
}
