enum ProfileExceptionCode {
  network,
  unauthenticated,
  permissionDenied,
  notFound,
  invalidFullName,
  unknown,
}

final class ProfileException implements Exception {
  final ProfileExceptionCode code;

  const ProfileException(this.code);
}
