import 'package:storefront/features/store/domain/store_exception.dart';

abstract final class StoreFailureMessageMapper {
  static String forCategories(StoreExceptionCode code) {
    return switch (code) {
      StoreExceptionCode.network =>
        'Check your internet connection and try again.',
      StoreExceptionCode.unauthenticated => 'Please sign in again.',
      StoreExceptionCode.permissionDenied =>
        'You do not have permission to view these categories.',
      StoreExceptionCode.unknown =>
        'Could not load categories. Please try again.',
    };
  }

  static String forLoad(StoreExceptionCode code) {
    return switch (code) {
      StoreExceptionCode.network =>
        'Check your internet connection and try again.',
      StoreExceptionCode.unauthenticated => 'Please sign in again.',
      StoreExceptionCode.permissionDenied =>
        'You do not have permission to view these products.',
      StoreExceptionCode.unknown =>
        'Could not load products. Please try again.',
    };
  }
}
