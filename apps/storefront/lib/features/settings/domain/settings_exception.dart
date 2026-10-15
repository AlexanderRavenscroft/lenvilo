enum SettingsExceptionCode {
  network,
  unauthenticated,
  permissionDenied,
  notFound,
  invalidFullName,
  unknown,
}

final class SettingsException implements Exception {
  final SettingsExceptionCode code;

  const SettingsException(this.code);
}
