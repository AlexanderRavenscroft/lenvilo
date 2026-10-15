enum SettingsExceptionCode { persistenceFailed, unknown }

final class SettingsException implements Exception {
  final SettingsExceptionCode code;

  const SettingsException(this.code);
}
