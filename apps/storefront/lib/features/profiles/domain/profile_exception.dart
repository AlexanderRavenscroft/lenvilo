enum ProfileExceptionCode {
  network,
  unauthenticated,
  permissionDenied,
  notFound,
  invalidFullName,
  invalidAddress,
  unknown,
}

final class ProfileException implements Exception {
  final ProfileExceptionCode code;

  const ProfileException(this.code);
}
