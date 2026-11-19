import 'package:storefront/features/store/domain/store_exception.dart';
import 'package:storefront/l10n/app_localizations.dart';

abstract final class StoreFailureMessageMapper {
  static String forBanners(AppLocalizations l10n, StoreExceptionCode code) =>
      _message(
        l10n,
        code,
        permissionDenied: l10n.bannerAccessDenied,
        fallback: l10n.bannerLoadFailed,
      );

  static String forCategories(AppLocalizations l10n, StoreExceptionCode code) =>
      _message(
        l10n,
        code,
        permissionDenied: l10n.categoryAccessDenied,
        fallback: l10n.categoryLoadFailed,
      );

  static String forLoad(AppLocalizations l10n, StoreExceptionCode code) =>
      _message(
        l10n,
        code,
        permissionDenied: l10n.productAccessDenied,
        fallback: l10n.productLoadFailed,
      );

  static String forWishlistLoad(
    AppLocalizations l10n,
    StoreExceptionCode code,
  ) => _message(
    l10n,
    code,
    permissionDenied: l10n.wishlistAccessDenied,
    fallback: l10n.wishlistLoadFailed,
  );

  static String forWishlistUpdate(
    AppLocalizations l10n,
    StoreExceptionCode code,
  ) => _message(
    l10n,
    code,
    permissionDenied: l10n.wishlistAccessDenied,
    fallback: l10n.wishlistUpdateFailed,
  );

  static String _message(
    AppLocalizations l10n,
    StoreExceptionCode code, {
    required String permissionDenied,
    required String fallback,
  }) => switch (code) {
    StoreExceptionCode.network => l10n.networkErrorRetry,
    StoreExceptionCode.unauthenticated => l10n.signInAgain,
    StoreExceptionCode.permissionDenied => permissionDenied,
    StoreExceptionCode.unknown => fallback,
  };
}
