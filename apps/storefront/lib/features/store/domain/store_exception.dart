enum StoreExceptionCode { network, unauthenticated, permissionDenied, unknown }

final class StoreException implements Exception {
  final StoreExceptionCode code;

  const StoreException(this.code);
}
