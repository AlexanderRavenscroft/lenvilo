import 'package:storefront/features/store/domain/store_exception.dart';

abstract final class WishlistFailureMessageMapper {
  static String forLoad(StoreExceptionCode code) =>
      _message(code, 'Could not load your wishlist. Please try again.');

  static String forUpdate(StoreExceptionCode code) =>
      _message(code, 'Could not update your wishlist. Please try again.');

  static String _message(StoreExceptionCode code, String fallback) =>
      switch (code) {
        StoreExceptionCode.network =>
          'Check your internet connection and try again.',
        StoreExceptionCode.unauthenticated => 'Please sign in again.',
        StoreExceptionCode.permissionDenied =>
          'You do not have permission to access this wishlist.',
        StoreExceptionCode.unknown => fallback,
      };
}
