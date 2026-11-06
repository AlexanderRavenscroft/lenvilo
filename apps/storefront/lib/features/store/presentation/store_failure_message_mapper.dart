import 'package:storefront/features/store/domain/store_exception.dart';

abstract final class StoreFailureMessageMapper {
  static String forBanners(StoreExceptionCode code) => _message(
    code,
    permissionDenied: 'You do not have permission to view these banners.',
    fallback: 'Could not load banners. Please try again.',
  );

  static String forCategories(StoreExceptionCode code) => _message(
    code,
    permissionDenied: 'You do not have permission to view these categories.',
    fallback: 'Could not load categories. Please try again.',
  );

  static String forLoad(StoreExceptionCode code) => _message(
    code,
    permissionDenied: 'You do not have permission to view these products.',
    fallback: 'Could not load products. Please try again.',
  );

  static String forWishlistLoad(StoreExceptionCode code) => _message(
    code,
    permissionDenied: 'You do not have permission to access this wishlist.',
    fallback: 'Could not load your wishlist. Please try again.',
  );

  static String forWishlistUpdate(StoreExceptionCode code) => _message(
    code,
    permissionDenied: 'You do not have permission to access this wishlist.',
    fallback: 'Could not update your wishlist. Please try again.',
  );

  static String _message(
    StoreExceptionCode code, {
    required String permissionDenied,
    required String fallback,
  }) => switch (code) {
    StoreExceptionCode.network =>
      'Check your internet connection and try again.',
    StoreExceptionCode.unauthenticated => 'Please sign in again.',
    StoreExceptionCode.permissionDenied => permissionDenied,
    StoreExceptionCode.unknown => fallback,
  };
}
