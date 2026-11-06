enum CartExceptionCode { network, unauthenticated, permissionDenied, unknown }

final class CartException implements Exception {
  final CartExceptionCode code;

  const CartException(this.code);
}
